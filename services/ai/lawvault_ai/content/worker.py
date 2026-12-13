"""Redis Streams consumer for `lv.jobs` (spec §13.1): group `ai-workers`, at-least-once delivery; jobs
left pending by a crashed worker are reclaimed after 15 minutes. Run: `make ai-worker`.

Two message kinds: `job` (content analysis of one original, then a correlation re-score of its case) and
`correlate` (re-score a case with the current correlation model, P2.4)."""

from __future__ import annotations

import contextlib
import json
import os
import signal
import socket
import time
from pathlib import Path
from typing import Any
from urllib.parse import urlsplit, urlunsplit

import httpx
import redis
import structlog

from lawvault_ai.common.logging import configure_logging
from lawvault_ai.content.registry import ModelUnavailableError, pinned
from lawvault_ai.content.runner import ContentApi, process_job

log = structlog.get_logger("worker")

STREAM = os.environ.get("AI_JOBS_STREAM", "lv.jobs")
GROUP = "ai-workers"
MAX_ATTEMPTS = 3
RECLAIM_IDLE_MS = 15 * 60 * 1000


def _env_file() -> dict[str, str]:
    """infra/.env, for running on the dev host next to the compose stack (absent in the worker image)."""
    up = Path(__file__).resolve().parents
    if len(up) <= 4:
        return {}
    p = up[4] / "infra" / ".env"
    out: dict[str, str] = {}
    if p.is_file():
        for line in p.read_text(encoding="utf-8").splitlines():
            if "=" in line and not line.lstrip().startswith("#"):
                k, v = line.split("=", 1)
                out[k.strip()] = v.strip().strip("'\"")
    return out


def _setting(name: str, env: dict[str, str], default: str | None = None) -> str:
    v = os.environ.get(name) or env.get(name) or default
    if not v:
        raise SystemExit(f"{name} is not set")
    return v


def _host_redis_url(url: str, env: dict[str, str]) -> str:
    """The compose URL names the `redis` service; from the host use the published port."""
    parts = urlsplit(url)
    if parts.hostname != "redis":
        return url
    port = env.get("REDIS_HOST_PORT", "6379")
    auth = parts.netloc.rsplit("@", 1)[0] + "@" if "@" in parts.netloc else ""
    return urlunsplit((parts.scheme, f"{auth}127.0.0.1:{port}", parts.path, parts.query, parts.fragment))


CONTENT_MODELS = ("faster-whisper-small", "yolo26n")


def verify_weights() -> dict[str, str]:
    """Checks each content model's weights against the registry SHA-256 once at start and logs the outcome.

    A missing or mismatching file does not stop the worker: the step that needs it is recorded as FAILED with
    the reason (never run on unverified weights)."""
    status: dict[str, str] = {}
    for name in CONTENT_MODELS:
        try:
            m = pinned(name)
            status[name] = "verified"
            log.info("model weights verified", model=name, sha256=m.sha256[:16])
        except ModelUnavailableError as e:
            status[name] = str(e)
            log.warning("model unavailable; its step will be recorded as failed", model=name, reason=str(e))
    return status


def main() -> None:
    configure_logging()
    verify_weights()
    env = _env_file()
    r = redis.Redis.from_url(
        os.environ.get("LV_REDIS_URL") or _host_redis_url(_setting("REDIS_URL", env), env),
        decode_responses=True,
        # Longer than the 5 s blocking read below (redis-py 8 defaults to a shorter socket timeout).
        socket_timeout=30,
        health_check_interval=30,
    )
    base = os.environ.get("LV_API_URL", "http://127.0.0.1:3000/api/v1")
    api = ContentApi(base, _setting("AI_SERVICE_TOKEN", env))
    global _corr_base, _corr_token
    _corr_base, _corr_token = base, _setting("AI_SERVICE_TOKEN", env)
    consumer = f"{socket.gethostname()}-{os.getpid()}"
    try:
        r.xgroup_create(STREAM, GROUP, id="0", mkstream=True)
    except redis.ResponseError as e:
        if "BUSYGROUP" not in str(e):
            raise
    stop = False

    def _stop(*_: object) -> None:
        nonlocal stop
        stop = True

    signal.signal(signal.SIGINT, _stop)
    signal.signal(signal.SIGTERM, _stop)
    log.info("worker ready", stream=STREAM, group=GROUP, consumer=consumer)
    while not stop:
        try:
            claimed: Any = r.xautoclaim(STREAM, GROUP, consumer, min_idle_time=RECLAIM_IDLE_MS, count=1)
            batch: Any = [(STREAM, claimed[1])] if claimed and claimed[1] else None
            if not batch:
                batch = r.xreadgroup(GROUP, consumer, {STREAM: ">"}, count=1, block=5000)
        except (redis.ConnectionError, redis.TimeoutError) as e:
            log.warning("redis unavailable, retrying", error=str(e))
            time.sleep(5)
            continue
        for _stream, messages in batch or []:
            for msg_id, fields in messages:
                handle(r, api, msg_id, fields)


_corr_base = ""
_corr_token = ""


def correlate(case_id: str | None) -> None:
    """Re-score a case; never fails the content job (the correlation extra may not be installed)."""
    if not case_id:
        return
    try:
        from lawvault_ai.correlation.service import CorrelationApi, correlate_case

        correlate_case(CorrelationApi(_corr_base, _corr_token), case_id)
    except ImportError as e:
        log.warning("correlation not installed (uv --group correlation)", error=str(e))
    except Exception as e:
        log.warning("correlation failed", case=case_id, error=f"{type(e).__name__}: {e}")


def handle(r: redis.Redis, api: ContentApi, msg_id: str, fields: dict[str, str]) -> None:
    if "correlate" in fields:
        try:
            correlate(str(json.loads(fields["correlate"])["caseId"]))
        except (KeyError, ValueError):
            log.error("malformed correlate message", id=msg_id)
        r.xack(STREAM, GROUP, msg_id)
        return
    try:
        job = json.loads(fields["job"])
        job_id = str(job["jobId"])
    except (KeyError, ValueError):
        log.error("malformed job message", id=msg_id)
        r.xack(STREAM, GROUP, msg_id)
        return
    try:
        process_job(api, job_id)
        r.xack(STREAM, GROUP, msg_id)
        correlate(job.get("caseId"))
    except httpx.HTTPStatusError as e:
        code = e.response.status_code
        # 404 (job gone) / 409 (already finished): nothing left to do for this message.
        if code in (404, 409):
            r.xack(STREAM, GROUP, msg_id)
            return
        log.warning("job failed, will retry", job=job_id, status=code)
        _retry_or_give_up(r, api, msg_id, job_id, f"HTTP {code}")
    except Exception as e:
        log.warning("job failed, will retry", job=job_id, error=f"{type(e).__name__}: {e}")
        _retry_or_give_up(r, api, msg_id, job_id, f"{type(e).__name__}: {e}")


def _retry_or_give_up(r: redis.Redis, api: ContentApi, msg_id: str, job_id: str, reason: str) -> None:
    pending = r.xpending_range(STREAM, GROUP, min=msg_id, max=msg_id, count=1)
    deliveries = int(pending[0]["times_delivered"]) if pending else 1
    if deliveries >= MAX_ATTEMPTS:
        with contextlib.suppress(httpx.HTTPError):
            api.finish(job_id, "FAILED", f"gave up after {deliveries} attempts: {reason}")
        r.xack(STREAM, GROUP, msg_id)


if __name__ == "__main__":
    main()
