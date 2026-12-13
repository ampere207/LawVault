"""Runs one analysis job end to end: start → fetch verified content (re-hashed here) → steps by media
type → post
derivatives and provenance runs → finish. Every call is idempotent on the API side, so a redelivered job
is safe."""

from __future__ import annotations

import hashlib
import os
import tempfile
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import httpx
import structlog

from lawvault_ai.content import steps
from lawvault_ai.content.provenance import Derivative, StepResult, now
from lawvault_ai.content.registry import ModelUnavailableError
from lawvault_ai.tamper.rules import ENGINE, Claims, Finding, screen, screening_run

log = structlog.get_logger("content")

TEXT_MIMES = ("text/", "application/json", "application/csv", "application/x-ndjson", "application/xml")


class ContentApi:
    """The API's internal endpoints for the AI worker (shared service token)."""

    def __init__(self, base_url: str, token: str, client: httpx.Client | None = None) -> None:
        self.base = base_url.rstrip("/")
        self.http = client or httpx.Client(timeout=httpx.Timeout(60.0, read=600.0))
        self.headers = {"x-lv-service-token": token}

    def _job(self, job_id: str, tail: str) -> str:
        return f"{self.base}/internal/analysis/jobs/{job_id}/{tail}"

    def start(self, job_id: str) -> dict[str, Any]:
        r = self.http.post(self._job(job_id, "start"), headers=self.headers)
        r.raise_for_status()
        out: dict[str, Any] = r.json()
        return out

    def download(self, content_path: str, dest: Path) -> str:
        h = hashlib.sha256()
        with self.http.stream("GET", self.base + content_path, headers=self.headers) as r:
            r.raise_for_status()
            with dest.open("wb") as f:
                for chunk in r.iter_bytes(1 << 20):
                    h.update(chunk)
                    f.write(chunk)
        return h.hexdigest()

    def derivative(self, job_id: str, pipeline: str, d: Derivative) -> dict[str, Any]:
        params = {"pipeline": pipeline, "name": d.name, "mimeType": d.mime_type, "sha256": d.sha256}
        if d.label:
            params["label"] = d.label
        r = self.http.post(
            self._job(job_id, "derivatives"),
            params=params,
            content=d.data,
            headers={**self.headers, "content-type": "application/octet-stream"},
        )
        r.raise_for_status()
        out: dict[str, Any] = r.json()
        return out

    def run(self, job_id: str, record: dict[str, Any]) -> None:
        self.http.post(self._job(job_id, "runs"), json=record, headers=self.headers).raise_for_status()

    def anomalies(self, job_id: str, findings: list[dict[str, Any]]) -> None:
        body = {"engine": ENGINE, "findings": findings}
        self.http.post(self._job(job_id, "anomalies"), json=body, headers=self.headers).raise_for_status()

    def finish(self, job_id: str, status: str, error: str | None = None) -> None:
        body: dict[str, Any] = {"status": status}
        if error:
            body["error"] = error[:2000]
        self.http.post(self._job(job_id, "finish"), json=body, headers=self.headers).raise_for_status()


@dataclass
class Outcome:
    status: str
    runs: list[StepResult]
    failed: list[str]


def _guard(pipeline: str, fn: Callable[[], StepResult], failed: list[str]) -> StepResult:
    """A failing step is recorded as FAILED with its reason; the other steps still run."""
    started = now()
    try:
        return fn()
    except (ModelUnavailableError, steps.ToolMissingError) as e:
        reason = str(e)
    except Exception as e:
        reason = f"{type(e).__name__}: {e}"
    log.warning("step failed", pipeline=pipeline, reason=reason)
    failed.append(f"{pipeline}: {reason}")
    r = StepResult(pipeline, "lawvault-ai", "0", {}, started, status="FAILED")
    r.warnings.append(reason[:500])
    r.finished = now()
    return r


def analyse(path: Path, mime: str, media_type: str, work: Path) -> Outcome:
    runs: list[StepResult] = []
    failed: list[str] = []
    texts: list[tuple[str, str]] = []

    def add(r: StepResult) -> StepResult:
        runs.append(r)
        for x in r.extracted:
            if x.text and x.kind in ("OCR_TEXT", "TRANSCRIPT", "DOC_TEXT"):
                texts.append((f"{r.pipeline}:{x.derivative or 'original'}", x.text))
        return r

    if media_type == "IMAGE":
        add(_guard("exif", lambda: steps.exif(path), failed))
        add(_guard("phash", lambda: steps.phash(path), failed))
        if mime in ("image/jpeg", "image/jpg"):
            add(_guard("ela", lambda: steps.ela(path), failed))
        add(_guard("ocr", lambda: steps.ocr_image(path), failed))
        frames: list[tuple[str, Path, float | None]] = [("original", path, None)]
        obj = add(_guard("objects", lambda: steps.objects(frames), failed))
        dets = obj.extracted[0].content["detections"] if obj.extracted else []
        add(_guard("plates", lambda: steps.plates(frames, dets), failed))
    elif media_type == "VIDEO":
        info: dict[str, Any] = {}

        def probe() -> StepResult:
            r, c = steps.media_info(path)
            info.update(c)
            return r

        add(_guard("media_info", probe, failed))
        add(_guard("video_segments", lambda: steps.video_segments(path), failed))
        kf: list[tuple[str, Path, float]] = []

        def frames_step() -> StepResult:
            r, f = steps.keyframes(path, work)
            kf.extend(f)
            return r

        add(_guard("keyframes", frames_step, failed))
        vframes: list[tuple[str, Path, float | None]] = [(n, p, t) for n, p, t in kf]
        if vframes:
            obj = add(_guard("objects", lambda: steps.objects(vframes), failed))
            dets = obj.extracted[0].content["detections"] if obj.extracted else []
            add(_guard("plates", lambda: steps.plates(vframes, dets), failed))
        if any(s.get("codec_type") == "audio" for s in info.get("streams", [])):
            add(_guard("transcript", lambda: steps.transcribe(steps.extract_audio(path, work)), failed))
    elif media_type == "AUDIO":
        add(_guard("media_info", lambda: steps.media_info(path)[0], failed))
        add(_guard("transcript", lambda: steps.transcribe(steps.extract_audio(path, work)), failed))
    elif mime == "application/pdf":
        add(_guard("exif", lambda: steps.exif(path), failed))
        scanned: list[int] = []

        def document_step() -> StepResult:
            r, no_text = steps.document(path)
            scanned.extend(no_text)
            return r

        add(_guard("document", document_step, failed))
        if scanned:
            add(_guard("ocr", lambda: steps.ocr_pdf_pages(path, scanned, work), failed))
    elif mime.startswith(TEXT_MIMES):
        add(_guard("text", lambda: steps.plain_text(path, mime), failed))
    else:
        return Outcome("SKIPPED_UNSUPPORTED", [], [])

    if texts:
        add(_guard("entities", lambda: steps.entities(texts), failed))
    ok = any(r.status == "SUCCEEDED" for r in runs)
    return Outcome("SUCCEEDED" if ok else "FAILED", runs, failed)


def tamper_screen(ev: dict[str, Any], outcome: Outcome) -> list[Finding] | None:
    """Spec §13.6 screening on the finished runs; adds its own provenance run. Never fails or blocks the job:
    a screening error is recorded as a FAILED `tamper` run and no anomalies are posted (None)."""
    if outcome.status == "SKIPPED_UNSUPPORTED":
        return None
    started = now()
    try:
        findings = screen(Claims.from_start(ev), outcome.runs)
    except Exception as e:
        log.warning("tamper screening failed", error=f"{type(e).__name__}: {e}")
        r = StepResult("tamper", ENGINE, "0", {}, started, status="FAILED")
        r.warnings.append(f"{type(e).__name__}: {e}"[:500])
        r.finished = now()
        outcome.runs.append(r)
        return None
    outcome.runs.append(screening_run(findings, started))
    return findings


def process_job(api: ContentApi, job_id: str) -> str:
    """Runs a job; returns the final status. Raises on transport errors (the message stays pending for
    retry)."""
    started = api.start(job_id)
    ev = started["evidence"]
    with tempfile.TemporaryDirectory(prefix="lv-job-") as tmp:
        work = Path(tmp)
        os.chmod(work, 0o700)
        src = work / "original"
        digest = api.download(started["contentPath"], src)
        if digest != ev["sha256"]:
            # Never analyse bytes that are not the registered original.
            api.finish(job_id, "FAILED", "content hash does not match the registered SHA-256")
            return "FAILED"
        outcome = analyse(src, ev["mimeType"].lower(), ev["mediaType"], work)
        findings = tamper_screen(ev, outcome)
        for r in outcome.runs:
            for d in r.derivatives:
                api.derivative(job_id, r.pipeline, d)
            api.run(job_id, r.record(ev["sha256"]))
        if findings is not None:
            api.anomalies(job_id, [f.as_json() for f in findings])
    error = "; ".join(outcome.failed) or None
    if outcome.status == "SKIPPED_UNSUPPORTED":
        error = f"no pipeline for {ev['mimeType']}"
    api.finish(job_id, outcome.status, error)
    log.info(
        "job done", job=job_id, status=outcome.status, runs=len(outcome.runs), failed=len(outcome.failed)
    )
    return outcome.status
