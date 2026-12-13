"""Pipeline fixture tests (need the `content` dependency group and the system tools; skipped otherwise)."""

from __future__ import annotations

import hashlib
import io
import json
import shutil
from pathlib import Path
from typing import Any

import httpx
import pytest

PIL = pytest.importorskip("PIL")
pytest.importorskip("pytesseract")
pytest.importorskip("imagehash")

from PIL import Image, ImageDraw, ImageFont  # noqa: E402

from lawvault_ai.content import runner, steps  # noqa: E402

FONT = Path(__file__).resolve().parents[3] / "packages" / "design-tokens" / "fonts" / "Inter-Variable.ttf"
needs_tools = pytest.mark.skipif(
    not (shutil.which("tesseract") and shutil.which("exiftool")), reason="tesseract/exiftool not installed"
)


def _fixture_jpeg(path: Path) -> bytes:
    """A 'photo' of a notice: a plate number and a phone number in clear type, with EXIF capture time."""
    im = Image.new("RGB", (900, 360), (238, 236, 230))
    d = ImageDraw.Draw(im)
    font = ImageFont.truetype(str(FONT), 54)
    d.text((40, 60), "KA 09 AB 1234", fill=(20, 20, 20), font=font)
    d.text((40, 180), "Call 9876543210", fill=(20, 20, 20), font=font)
    exif = Image.Exif()
    exif[0x8769] = {0x9003: "2026:12:01 14:03:11"}  # ExifIFD → DateTimeOriginal
    exif[0x0131] = "LawVault fixture"  # Software
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=95, exif=exif)
    path.write_bytes(buf.getvalue())
    return buf.getvalue()


@needs_tools
def test_image_steps_golden(tmp_path: Path) -> None:
    img = tmp_path / "notice.jpg"
    _fixture_jpeg(img)

    ex = steps.exif(img)
    summary = ex.extracted[0].content["summary"]
    assert summary["DateTimeOriginal"] == "2026:12:01 14:03:11"
    assert summary["Software"] == "LawVault fixture"
    assert "SourceFile" not in ex.extracted[0].content["tags"]  # no worker paths leak

    ocr = steps.ocr_image(img)
    text = ocr.extracted[0].text or ""
    assert "KA 09 AB 1234" in text
    assert "9876543210" in text

    ents = steps.entities([("ocr:original", text)])
    kinds = {(e["type"], e["normalized"]) for e in ents.extracted[0].content["entities"]}
    assert ("VEHICLE_NUMBER", "KA 09 AB 1234") in kinds
    assert ("PHONE", "+919876543210") in kinds

    ph = steps.phash(img).extracted[0].content
    assert len(ph["phash"]) == 16
    assert ph == steps.phash(img).extracted[0].content  # deterministic

    ela = steps.ela(img)
    assert ela.derivatives[0].name == "ela-heatmap.png"
    assert ela.derivatives[0].data[:8] == b"\x89PNG\r\n\x1a\n"
    assert ela.extracted[0].derivative == "ela-heatmap.png"
    assert "Screening signal" in (ela.limitations or "")


@needs_tools
def test_analyse_records_unavailable_model_as_failed_step(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    """Without pinned weights the detector step is FAILED with its reason; the other steps still succeed."""
    img = tmp_path / "notice.jpg"
    _fixture_jpeg(img)
    monkeypatch.setenv("LV_MODELS_ROOT", str(tmp_path / "no-models"))
    steps._yolo.cache_clear()
    out = runner.analyse(img, "image/jpeg", "IMAGE", tmp_path)
    by = {r.pipeline: r for r in out.runs}
    assert out.status == "SUCCEEDED"
    assert by["objects"].status == "FAILED"
    assert "weights for yolo26n missing" in by["objects"].warnings[0]
    assert by["ocr"].status == "SUCCEEDED"
    assert by["entities"].status == "SUCCEEDED"
    assert any(f.startswith("objects:") for f in out.failed)


def _mixed_pdf(path: Path, tmp: Path) -> None:
    """Page 1 has a text layer (typst); page 2 is a scanned page: an image with no text layer."""
    pytest.importorskip("typst")
    pypdf = pytest.importorskip("pypdf")
    import typst

    src = tmp / "memo.typ"
    src.write_text("#set page(width: 210mm, height: 297mm)\nSeizure memo for case LV-CASE-2026-0001\n")
    text_page = typst.compile(str(src), font_paths=[str(FONT.parent)], ignore_system_fonts=True)
    scan = Image.new("RGB", (1240, 1754), (250, 250, 248))  # A4 at 150 dpi
    d = ImageDraw.Draw(scan)
    font = ImageFont.truetype(str(FONT), 64)
    d.text((100, 200), "KA 09 AB 1234", fill=(15, 15, 15), font=font)
    d.text((100, 360), "Call 9876543210", fill=(15, 15, 15), font=font)
    buf = io.BytesIO()
    scan.save(buf, "PDF", resolution=150)
    w = pypdf.PdfWriter()
    for blob in (text_page, buf.getvalue()):
        for page in pypdf.PdfReader(io.BytesIO(blob)).pages:
            w.add_page(page)
    with path.open("wb") as f:
        w.write(f)


@needs_tools
def test_scanned_pdf_pages_are_ocred_and_recorded(tmp_path: Path) -> None:
    pytest.importorskip("pypdfium2")
    pdf = tmp_path / "memo.pdf"
    _mixed_pdf(pdf, tmp_path)
    original = pdf.read_bytes()

    out = runner.analyse(pdf, "application/pdf", "DOCUMENT", tmp_path)
    by = {r.pipeline: r for r in out.runs}
    assert out.status == "SUCCEEDED", out.failed
    doc = by["document"]
    assert doc.extracted[0].content["pagesWithoutTextLayer"] == [2]
    assert "Seizure memo" in (doc.extracted[1].text or "")
    # Only the scanned page went to OCR, and the provenance says which page, how it was rendered and by what.
    ocr = by["ocr"]
    assert ocr.config["pages"] == [2]
    assert ocr.config["renderer"] == "pypdfium2"
    assert ocr.config["dpi"] == steps.OCR_PDF_DPI
    assert ocr.config["rendererVersion"]
    [page2] = ocr.extracted
    assert page2.kind == "OCR_TEXT"
    assert page2.content == {"source": "pdf-page", "page": 2}
    assert "KA 09 AB 1234" in (page2.text or "")
    # OCR text joins the text layer in entity extraction.
    found = {e["value"] for e in by["entities"].extracted[0].content["entities"]}
    assert "9876543210" in found
    # Rendering is a read: the original is unchanged and the page images are not left behind.
    assert pdf.read_bytes() == original
    assert not list(tmp_path.glob("pdf-page-*.png"))


def test_pdf_with_a_full_text_layer_skips_ocr(tmp_path: Path) -> None:
    pypdf = pytest.importorskip("pypdf")
    pytest.importorskip("typst")
    import typst

    src = tmp_path / "memo.typ"
    src.write_text("Seizure memo\n")
    pdf = tmp_path / "memo.pdf"
    pdf.write_bytes(typst.compile(str(src), font_paths=[str(FONT.parent)], ignore_system_fonts=True))
    assert pypdf.PdfReader(str(pdf)).pages
    r, no_text = steps.document(pdf)
    assert no_text == []
    assert r.warnings == []


def test_unsupported_format_is_recorded(tmp_path: Path) -> None:
    f = tmp_path / "blob"
    f.write_bytes(b"\x00\x01")
    assert runner.analyse(f, "application/octet-stream", "OTHER", tmp_path).status == "SKIPPED_UNSUPPORTED"


class FakeApi:
    """The API's internal endpoints, in memory, via httpx.MockTransport."""

    def __init__(self, content: bytes, registered_sha: str, mime: str = "text/plain") -> None:
        self.content = content
        self.sha = registered_sha
        self.mime = mime
        self.calls: list[str] = []
        self.runs: list[dict[str, Any]] = []
        self.finished: dict[str, Any] = {}
        self.anomalies: dict[str, Any] | None = None

    def __call__(self, req: httpx.Request) -> httpx.Response:
        path = req.url.path
        assert req.headers["x-lv-service-token"] == "t" * 40
        tail = path.rsplit("/", 1)[-1]
        self.calls.append(tail)
        if tail == "start":
            return httpx.Response(
                200,
                json={
                    "job": {"id": "j1", "pipeline": "content", "attempts": 1},
                    "evidence": {
                        "id": "e1",
                        "code": "LV-EV-2026-000001",
                        "caseId": "c1",
                        "sha256": self.sha,
                        "sizeBytes": len(self.content),
                        "mimeType": self.mime,
                        "mediaType": "DOCUMENT",
                        "originalFilename": "notes.txt",
                    },
                    "contentPath": "/internal/analysis/jobs/j1/content?exp=1&sig=x",
                },
            )
        if tail == "content":
            return httpx.Response(200, content=self.content)
        if tail == "runs":
            self.runs.append(json.loads(req.content))
            return httpx.Response(201, json={"id": "r", "replay": False})
        if tail == "anomalies":
            self.anomalies = json.loads(req.content)
            return httpx.Response(200, json={"open": 0})
        if tail == "finish":
            self.finished = json.loads(req.content)
            return httpx.Response(201, json={"ok": True})
        return httpx.Response(404)


def _api(fake: FakeApi) -> runner.ContentApi:
    return runner.ContentApi("http://api/api/v1", "t" * 40, httpx.Client(transport=httpx.MockTransport(fake)))


def test_process_job_text_end_to_end() -> None:
    body = b"Suspect phone 9876543210, vehicle MH 12 DE 1433."
    fake = FakeApi(body, hashlib.sha256(body).hexdigest())
    assert runner.process_job(_api(fake), "j1") == "SUCCEEDED"
    assert fake.calls == ["start", "content", "runs", "runs", "runs", "anomalies", "finish"]
    assert [r["pipeline"] for r in fake.runs] == ["text", "entities", "tamper"]
    assert fake.anomalies == {"engine": "lawvault-tamper", "findings": []}
    for r in fake.runs:
        assert r["inputSha256"] == [fake.sha]
    ents = fake.runs[1]["extracted"][0]["content"]["entities"]
    assert {e["normalized"] for e in ents} == {"+919876543210", "MH 12 DE 1433"}
    assert fake.finished == {"status": "SUCCEEDED"}


def test_process_job_refuses_bytes_that_are_not_the_original() -> None:
    fake = FakeApi(b"tampered", "0" * 64)
    assert runner.process_job(_api(fake), "j1") == "FAILED"
    assert fake.calls == ["start", "content", "finish"]
    assert fake.runs == []
    assert "does not match" in fake.finished["error"]
