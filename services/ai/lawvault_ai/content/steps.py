"""Pipeline steps (spec §13.3). Each step reads the verified original (or a derivative made from it) and
returns a
StepResult with its own provenance. Steps never write back to the original."""

from __future__ import annotations

import io
import json
import re
import shutil
import subprocess
from functools import cache
from pathlib import Path
from typing import Any

from lawvault_ai.content.entities import extract_entities
from lawvault_ai.content.plates import normalize_plate
from lawvault_ai.content.provenance import Derivative, Extracted, StepResult, now
from lawvault_ai.content.registry import pinned

OCR_LANGS = "eng+hin+kan"
VEHICLE_CLASSES = {"car", "truck", "bus", "motorcycle"}
MAX_KEYFRAMES = 12
TEXT_LIMIT = 200_000


class ToolMissingError(RuntimeError):
    """A system tool (exiftool, ffmpeg, tesseract) is not installed on this worker."""


def _run(args: list[str], timeout: int = 600) -> subprocess.CompletedProcess[bytes]:
    if shutil.which(args[0]) is None:
        raise ToolMissingError(f"{args[0]} is not installed")
    return subprocess.run(args, capture_output=True, timeout=timeout, check=True)  # noqa: S603


@cache
def _tool_version(tool: str) -> str:
    try:
        if tool == "exiftool":
            return _run(["exiftool", "-ver"]).stdout.decode().strip()
        if tool in ("ffmpeg", "ffprobe"):
            first = _run([tool, "-version"]).stdout.decode().splitlines()[0]
            return first.split(" ")[2]
        if tool == "tesseract":
            return _run(["tesseract", "--version"]).stdout.decode().splitlines()[0].split(" ")[-1]
    except (ToolMissingError, subprocess.SubprocessError, IndexError):
        return "unknown"
    return "unknown"


def _pkg_version(name: str) -> str:
    from importlib.metadata import version

    return version(name)


# ---- images
# --------------------------------------------------------------------------------------------------


_EXIF_DROP = {
    "SourceFile",
    "Directory",
    "FileName",
    "FilePermissions",
    "FileAccessDate",
    "FileInodeChangeDate",
}
_EXIF_SUMMARY = [
    "DateTimeOriginal",
    "CreateDate",
    "ModifyDate",
    "OffsetTimeOriginal",
    "GPSLatitude",
    "GPSLongitude",
    "GPSAltitude",
    "Make",
    "Model",
    "Software",
    "ImageWidth",
    "ImageHeight",
    "Producer",
    "Creator",
    "Author",
    "Duration",
]


def exif(path: Path) -> StepResult:
    r = StepResult("exif", "exiftool", _tool_version("exiftool"), {"args": ["-json", "-n"]}, now())
    tags: dict[str, Any] = json.loads(_run(["exiftool", "-json", "-n", str(path)]).stdout)[0]
    # Host paths and file-system times describe this worker's temp copy, not the evidence.
    tags = {k: v for k, v in tags.items() if k not in _EXIF_DROP and not k.startswith("FileModify")}
    summary = {k: tags[k] for k in _EXIF_SUMMARY if k in tags}
    r.extracted.append(Extracted("EXIF", content={"summary": summary, "tags": tags}))
    r.limitations = (
        "Embedded metadata is a claim written by the capturing or editing software; it can be edited."
    )
    r.finished = now()
    return r


def ocr_image(path: Path, pipeline: str = "ocr", source: str = "image") -> StepResult:
    import pytesseract
    from PIL import Image

    cfg = {"lang": OCR_LANGS, "psm": 3, "oem": 1}
    r = StepResult(pipeline, "tesseract", _tool_version("tesseract"), cfg, now())
    with Image.open(path) as im:
        rgb = im.convert("RGB")
        data = pytesseract.image_to_data(
            rgb, lang=OCR_LANGS, config="--psm 3 --oem 1", output_type=pytesseract.Output.DICT
        )
        text = pytesseract.image_to_string(rgb, lang=OCR_LANGS, config="--psm 3 --oem 1").strip()
    confs = [
        float(c) for c, w in zip(data["conf"], data["text"], strict=True) if str(w).strip() and float(c) >= 0
    ]
    mean = sum(confs) / len(confs) / 100 if confs else None
    if text:
        r.extracted.append(
            Extracted("OCR_TEXT", text=text[:TEXT_LIMIT], confidence=mean, content={"source": source})
        )
    else:
        r.warnings.append("no text found")
    if mean is not None and mean < 0.6:
        r.warnings.append("low OCR confidence")
    r.limitations = "OCR misreads characters (O/0, I/1); check against the image."
    r.finished = now()
    return r


def phash(path: Path) -> StepResult:
    import imagehash
    from PIL import Image

    r = StepResult("phash", "imagehash", _pkg_version("imagehash"), {"hashSize": 8}, now())
    with Image.open(path) as im:
        content = {
            "phash": str(imagehash.phash(im)),
            "dhash": str(imagehash.dhash(im)),
            "ahash": str(imagehash.average_hash(im)),
        }
    r.extracted.append(Extracted("PHASH", content=content))
    r.finished = now()
    return r


def ela(path: Path, quality: int = 90) -> StepResult:
    """Error level analysis for JPEGs: resave at `quality`, amplify the difference into a heatmap."""
    from PIL import Image, ImageChops, ImageFilter

    from lawvault_ai.tamper.ela import ELA_VERSION, block_score

    cfg = {"quality": quality, "amplify": "max-to-255", "score": ELA_VERSION}
    r = StepResult("ela", "pillow", _pkg_version("pillow"), cfg, now())
    with Image.open(path) as im:
        orig = im.convert("RGB")
    buf = io.BytesIO()
    orig.save(buf, "JPEG", quality=quality)
    buf.seek(0)
    with Image.open(buf) as resaved:
        diff = ImageChops.difference(orig, resaved.convert("RGB"))
    extrema: Any = diff.getextrema()  # per band: ((lo, hi), ...)
    max_diff = int(max(hi for _lo, hi in extrema)) or 1
    gray = diff.convert("L")
    hist = gray.histogram()
    total = sum(hist) or 1
    mean = sum(i * n for i, n in enumerate(hist)) / total
    scored = block_score(gray, orig.convert("L").filter(ImageFilter.FIND_EDGES))
    heat = gray.point(lambda v: min(255, v * 255 // max_diff))
    out = io.BytesIO()
    heat.save(out, "PNG", optimize=True)
    r.derivatives.append(Derivative("ela-heatmap.png", "image/png", out.getvalue(), "ELA heatmap"))
    r.extracted.append(
        Extracted(
            "ELA",
            content={
                "maxDiff": max_diff,
                "meanDiff": round(mean, 3),
                "quality": quality,
                "scoreVersion": ELA_VERSION,
                **scored,
            },
            derivative="ela-heatmap.png",
        )
    )
    r.limitations = (
        "Screening signal only: ELA has a high false-positive rate (resaves, filters, text edges). "
        "Bright regions are prompts for an expert, not evidence of editing."
    )
    r.finished = now()
    return r


@cache
def _yolo() -> Any:  # noqa: ANN401 — untyped ultralytics model
    from ultralytics import YOLO  # type: ignore[attr-defined]

    return YOLO(str(pinned("yolo26n").path))


def objects(frames: list[tuple[str, Path, float | None]], conf: float = 0.25) -> StepResult:
    """YOLO detections on each image/keyframe: [(name, path, time-in-video or None)]."""
    m = pinned("yolo26n")
    r = StepResult(
        "objects", "ultralytics", _pkg_version("ultralytics"), {"conf": conf, "imgsz": 640}, now(), model=m
    )
    dets: list[dict[str, Any]] = []
    model = _yolo()
    from PIL import Image

    for name, p, t in frames:
        # Decoded pixels, not a path: the worker's temp copy has no file extension.
        with Image.open(p) as im:
            res = model.predict(im.convert("RGB"), conf=conf, imgsz=640, verbose=False)[0]
        names = res.names
        for b in res.boxes:
            x1, y1, x2, y2 = (round(float(v), 1) for v in b.xyxy[0].tolist())
            dets.append(
                {
                    "frame": name,
                    "t": t,
                    "class": names[int(b.cls[0])],
                    "confidence": round(float(b.conf[0]), 4),
                    "box": [x1, y1, x2, y2],
                }
            )
    counts: dict[str, int] = {}
    for d in dets:
        counts[d["class"]] = counts.get(d["class"], 0) + 1
    r.extracted.append(Extracted("OBJECTS", content={"detections": dets, "counts": counts}))
    r.limitations = "General-purpose COCO detector; small, occluded or night-time objects are often missed."
    r.finished = now()
    return r


def plates(frames: list[tuple[str, Path, float | None]], detections: list[dict[str, Any]]) -> StepResult:
    """Vehicle boxes from the detector → crop → OCR → Indian plate format.

    No dedicated plate detector is pinned yet (spec §13.3 leaves the model to be chosen from a primary
    source), so plates are read from vehicle crops."""
    import pytesseract
    from PIL import Image

    cfg = {"lang": "eng", "psm": 11, "from": "vehicle-crops", "classes": sorted(VEHICLE_CLASSES)}
    r = StepResult("plates", "tesseract", _tool_version("tesseract"), cfg, now())
    by_frame = {n: (p, t) for n, p, t in frames}
    found: list[dict[str, Any]] = []
    k = 0
    for d in detections:
        if d["class"] not in VEHICLE_CLASSES or d["frame"] not in by_frame:
            continue
        p, t = by_frame[d["frame"]]
        with Image.open(p) as im:
            x1, y1, x2, y2 = d["box"]
            crop = im.convert("RGB").crop((int(x1), int(y1), int(x2), int(y2)))
        if crop.width < 40 or crop.height < 20:
            continue
        big = crop.resize((crop.width * 2, crop.height * 2))
        text = pytesseract.image_to_string(big, lang="eng", config="--psm 11")
        tokens = re.findall(r"[A-Za-z0-9]+", text)
        for i in range(len(tokens)):
            for j in range(min(len(tokens), i + 4), i, -1):
                res = normalize_plate("".join(tokens[i:j]))
                if res:
                    k += 1
                    name = f"plate-{k:03d}.jpg"
                    buf = io.BytesIO()
                    crop.save(buf, "JPEG", quality=92)
                    r.derivatives.append(
                        Derivative(name, "image/jpeg", buf.getvalue(), f"Vehicle crop {res[0]}")
                    )
                    found.append(
                        {
                            "plate": res[0],
                            "raw": " ".join(tokens[i:j]),
                            "corrected": res[1],
                            "frame": d["frame"],
                            "t": t,
                            "box": d["box"],
                            "vehicleConfidence": d["confidence"],
                            "crop": name,
                        }
                    )
                    break
            else:
                continue
            break
    r.extracted.append(Extracted("PLATES", content={"plates": found}))
    if not found:
        r.warnings.append("no plate read")
    r.limitations = (
        "Plates are read by OCR from vehicle crops (no dedicated plate detector yet); expect misses on "
        "small, angled or dirty plates. Corrected readings changed letters/digits by position — "
        "verify visually."
    )
    r.finished = now()
    return r


# ---- audio / video
# --------------------------------------------------------------------------------------------


def media_info(path: Path) -> tuple[StepResult, dict[str, Any]]:
    args = ["ffprobe", "-v", "error", "-print_format", "json", "-show_format", "-show_streams"]
    r = StepResult("media_info", "ffprobe", _tool_version("ffprobe"), {"args": args[1:]}, now())
    info: dict[str, Any] = json.loads(_run([*args, str(path)]).stdout)
    fmt = info.get("format", {})
    fmt.pop("filename", None)
    streams = [
        {
            k: s.get(k)
            for k in (
                "index",
                "codec_type",
                "codec_name",
                "width",
                "height",
                "r_frame_rate",
                "sample_rate",
                "channels",
                "duration",
            )
            if s.get(k) is not None
        }
        for s in info.get("streams", [])
    ]
    tags = fmt.get("tags", {})
    content = {
        "format": fmt.get("format_name"),
        "duration": float(fmt["duration"]) if "duration" in fmt else None,
        "streams": streams,
        "tags": tags,
    }
    r.extracted.append(Extracted("MEDIA_INFO", content=content))
    r.finished = now()
    return r, content


def video_segments(path: Path) -> StepResult:
    """Resolution of every keyframe of the first video stream (spec §13.6: sudden resolution changes between
    segments can mean spliced footage). Codec changes inside one stream are not visible to ffprobe."""
    args = [
        "ffprobe", "-v", "error", "-select_streams", "v:0", "-skip_frame", "nokey",
        "-show_entries", "frame=width,height,pts_time", "-of", "json",
    ]  # fmt: skip
    r = StepResult("video_segments", "ffprobe", _tool_version("ffprobe"), {"args": args[1:]}, now())
    frames = json.loads(_run([*args, str(path)]).stdout).get("frames", [])
    segments: list[dict[str, Any]] = []
    for f in frames:
        size = [f.get("width"), f.get("height")]
        t = float(f["pts_time"]) if f.get("pts_time") not in (None, "N/A") else None
        if not segments or segments[-1]["size"] != size:
            segments.append({"size": size, "from": t})
    r.extracted.append(Extracted("MEDIA_INFO", content={"keyframes": len(frames), "segments": segments}))
    r.finished = now()
    return r


_PTS = re.compile(rb"pts_time:([0-9.]+)")


def keyframes(
    path: Path, work: Path, threshold: float = 0.3
) -> tuple[StepResult, list[tuple[str, Path, float]]]:
    """Scene-change keyframes (ffmpeg `select='gt(scene,0.3)'`), at most 1 per second and MAX_KEYFRAMES;
    always
    includes the first frame."""
    vf = f"select='eq(n,0)+gt(scene,{threshold})',showinfo"
    cfg = {"vf": vf, "fpsCap": 1, "max": MAX_KEYFRAMES, "jpegQ": 3}
    r = StepResult("keyframes", "ffmpeg", _tool_version("ffmpeg"), cfg, now())
    out = work / "kf"
    out.mkdir(exist_ok=True)
    proc = _run(
        [
            "ffmpeg",
            "-nostdin",
            "-hide_banner",
            "-i",
            str(path),
            "-vf",
            vf,
            "-fps_mode",
            "vfr",
            "-q:v",
            "3",
            "-frames:v",
            str(MAX_KEYFRAMES * 4),
            str(out / "kf-%03d.jpg"),
        ]
    )
    times = [float(t) for t in _PTS.findall(proc.stderr)]
    files = sorted(out.glob("kf-*.jpg"))
    frames: list[tuple[str, Path, float]] = []
    last = -1.0
    for f, t in zip(files, times, strict=False):
        if frames and t - last < 1.0:
            continue
        if len(frames) >= MAX_KEYFRAMES:
            r.warnings.append(f"keyframes capped at {MAX_KEYFRAMES}")
            break
        name = f"keyframe-{len(frames) + 1:03d}.jpg"
        frames.append((name, f, round(t, 3)))
        last = t
        r.derivatives.append(Derivative(name, "image/jpeg", f.read_bytes(), f"Keyframe at {t:.1f}s"))
    r.extracted.append(
        Extracted("KEYFRAMES", content={"keyframes": [{"name": n, "t": t} for n, _p, t in frames]})
    )
    r.finished = now()
    return r, frames


def extract_audio(path: Path, work: Path) -> Path:
    wav = work / "audio.wav"
    _run(
        [
            "ffmpeg",
            "-nostdin",
            "-hide_banner",
            "-y",
            "-i",
            str(path),
            "-vn",
            "-ac",
            "1",
            "-ar",
            "16000",
            str(wav),
        ]
    )
    return wav


@cache
def _whisper() -> Any:  # noqa: ANN401 — untyped faster-whisper model
    from faster_whisper import WhisperModel

    return WhisperModel(str(pinned("faster-whisper-small").directory), device="cpu", compute_type="int8")


def transcribe(audio: Path) -> StepResult:
    m = pinned("faster-whisper-small")
    cfg = {"beamSize": 5, "vadFilter": True, "computeType": "int8", "languages": "auto"}
    r = StepResult("transcript", "faster-whisper", _pkg_version("faster-whisper"), cfg, now(), model=m)
    # 16 kHz mono PCM decoded by ffmpeg (extract_audio), handed over as samples: avoids faster-whisper's own
    # PyAV decoding, whose API changed in PyAV 19.
    import wave

    import numpy as np

    with wave.open(str(audio), "rb") as w:
        pcm = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16)
    samples = pcm.astype(np.float32) / 32768.0
    segments, info = _whisper().transcribe(samples, beam_size=5, vad_filter=True)
    segs = [
        {
            "start": round(s.start, 2),
            "end": round(s.end, 2),
            "text": s.text.strip(),
            "avgLogprob": round(s.avg_logprob, 3),
            "noSpeechProb": round(s.no_speech_prob, 3),
        }
        for s in segments
    ]
    text = " ".join(s["text"] for s in segs).strip()
    if text:
        r.extracted.append(
            Extracted(
                "TRANSCRIPT",
                text=text[:TEXT_LIMIT],
                language=info.language,
                confidence=float(info.language_probability),
                content={"segments": segs, "duration": round(info.duration, 2)},
            )
        )
    else:
        r.warnings.append("no speech detected")
    r.limitations = (
        "Automatic transcript: names, numbers and mixed-language speech are often wrong; "
        "check against the audio."
    )
    r.finished = now()
    return r


# ---- documents and text
# ---------------------------------------------------------------------------------------


def document(path: Path) -> tuple[StepResult, list[int]]:
    """Text layer of a PDF. Also returns the 1-based numbers of pages with no text layer (scanned pages)."""
    from pypdf import PdfReader

    r = StepResult("document", "pypdf", _pkg_version("pypdf"), {"textLayer": True}, now())
    reader = PdfReader(str(path))
    meta = {k.lstrip("/"): str(v) for k, v in (reader.metadata or {}).items()}
    pages = [(p.extract_text() or "").strip() for p in reader.pages]
    no_text = [i + 1 for i, t in enumerate(pages) if not t]
    r.extracted.append(
        Extracted("DOC_META", content={"pages": len(pages), "pagesWithoutTextLayer": no_text, "info": meta})
    )
    text = "\n\n".join(pages).strip()
    if text:
        r.extracted.append(Extracted("DOC_TEXT", text=text[:TEXT_LIMIT], content={"source": "text-layer"}))
    if no_text:
        r.warnings.append(f"{len(no_text)} of {len(pages)} page(s) have no text layer (scanned?)")
    r.finished = now()
    return r, no_text


OCR_PDF_DPI = 200
OCR_PDF_MAX_PAGES = 50


def ocr_pdf_pages(path: Path, pages: list[int], work: Path) -> StepResult:
    """Renders the given 1-based PDF pages (those without a text layer) with PDFium; OCRs each with Tesseract.

    The rendered page images are working files, not evidence derivatives: the provenance records the renderer,
    its version, the resolution and exactly which pages were OCR'd, so the step can be repeated.
    """
    import pypdfium2 as pdfium

    todo = pages[:OCR_PDF_MAX_PAGES]
    cfg = {
        "lang": OCR_LANGS,
        "psm": 3,
        "oem": 1,
        "renderer": "pypdfium2",
        "rendererVersion": _pkg_version("pypdfium2"),
        "dpi": OCR_PDF_DPI,
        "pages": todo,
    }
    r = StepResult("ocr", "tesseract", _tool_version("tesseract"), cfg, now())
    if len(pages) > len(todo):
        r.warnings.append(f"only the first {len(todo)} of {len(pages)} pages without text were OCR'd")
    pdf = pdfium.PdfDocument(str(path))
    try:
        confs: list[float] = []
        for n in todo:
            img = work / f"pdf-page-{n}.png"
            page = pdf[n - 1]
            try:
                page.render(scale=OCR_PDF_DPI / 72).to_pil().save(img)
            finally:
                page.close()
            one = ocr_image(img, pipeline="ocr", source="pdf-page")
            img.unlink(missing_ok=True)
            for x in one.extracted:
                x.content = {**(x.content or {}), "page": n}
                r.extracted.append(x)
                if x.confidence is not None:
                    confs.append(x.confidence)
            if not one.extracted:
                r.warnings.append(f"page {n}: no text found")
    finally:
        pdf.close()
    if confs and sum(confs) / len(confs) < 0.6:
        r.warnings.append("low OCR confidence")
    r.limitations = (
        "OCR of scanned pages misreads characters (O/0, I/1) and layout; check against the page image."
    )
    r.finished = now()
    return r


def plain_text(path: Path, mime: str) -> StepResult:
    r = StepResult("text", "python", "3.12", {"decode": "utf-8", "errors": "replace", "mime": mime}, now())
    text = path.read_bytes()[: TEXT_LIMIT * 4].decode("utf-8", errors="replace")
    r.extracted.append(Extracted("DOC_TEXT", text=text[:TEXT_LIMIT], content={"source": "file"}))
    r.finished = now()
    return r


def entities(texts: list[tuple[str, str]]) -> StepResult:
    r = StepResult(
        "entities", "lawvault-regex", "1", {"types": "PHONE,EMAIL,UPI_ID,IMEI,IP,MAC,VEHICLE"}, now()
    )
    found = [e.as_json() for source, text in texts for e in extract_entities(text, source)]
    r.extracted.append(Extracted("ENTITIES", content={"entities": found}))
    r.limitations = "Pattern matches, not identities: a number in a photo is not proof of who used it."
    r.finished = now()
    return r
