"""Pinned model registry (spec §13.2): a worker refuses to run a model whose weights are not pinned or do
not match."""

from __future__ import annotations

import hashlib
import os
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import yaml

SERVICE_ROOT = Path(__file__).resolve().parents[2]


class ModelUnavailableError(RuntimeError):
    """The model is not pinned, its weights are missing, or they do not match the pinned SHA-256."""


@dataclass(frozen=True)
class PinnedModel:
    name: str
    revision: str
    licence: str
    path: Path
    sha256: str

    @property
    def directory(self) -> Path:
        return self.path.parent


def _models_root() -> Path:
    return Path(os.environ.get("LV_MODELS_ROOT", str(SERVICE_ROOT)))


def load_registry(path: Path | None = None) -> dict[str, PinnedModel]:
    p = path or SERVICE_ROOT / "models" / "registry.yaml"
    raw: dict[str, Any] = yaml.safe_load(p.read_text(encoding="utf-8"))
    out: dict[str, PinnedModel] = {}
    for m in raw.get("models", []):
        out[m["name"]] = PinnedModel(
            name=m["name"],
            revision=str(m["revision"]),
            licence=str(m["licence"]),
            path=_models_root() / m["path"],
            sha256=str(m["sha256"]),
        )
    return out


def file_sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


_verified: dict[str, tuple[float, int]] = {}


def pinned(name: str, registry: dict[str, PinnedModel] | None = None) -> PinnedModel:
    """The pinned model, after checking its weights file against the registry (cached per file mtime/size)."""
    reg = registry if registry is not None else load_registry()
    m = reg.get(name)
    if m is None:
        raise ModelUnavailableError(f"model {name} is not pinned in models/registry.yaml")
    if not m.path.is_file():
        raise ModelUnavailableError(f"weights for {name} missing at {m.path.name} (see registry source)")
    st = m.path.stat()
    stamp = (st.st_mtime, st.st_size)
    if _verified.get(str(m.path)) != stamp:
        if file_sha256(m.path) != m.sha256:
            raise ModelUnavailableError(f"weights for {name} do not match the pinned SHA-256")
        _verified[str(m.path)] = stamp
    return m
