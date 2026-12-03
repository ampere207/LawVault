"""Candidate retrieval (spec §13.5): score a pair only if it shares at least one block, instead of all
N(N-1)/2.

Blocks (same case always required — callers pass one case's items):
  time      4-hour buckets; an item also matches the neighbouring buckets (≈ ±4-8 h window, ADR-008)
  place     geohash-6 cell (≈ 1.2 x 0.6 km) or one of its 8 neighbours
  entity    a shared extracted entity (plate, phone, UPI, IMEI, e-mail)
  device / collector   the same device id or the same collecting user
  pHash     LSH: the 64-bit pHash split into 4 bands of 16 bits; a shared band = candidate near-duplicate
  hash      identical SHA-256
Not implemented: embedding ANN neighbours for text (spec §13.5 item 6; no embeddings yet — ADR-008).
"""

from __future__ import annotations

from collections import defaultdict
from collections.abc import Iterable
from datetime import UTC

from lawvault_ai.correlation.features import PairItem, geohash

TIME_BUCKET_S = 4 * 3600  # ADR-008: chosen on E2 (the spec example ±30 min loses links)
GH6_LAT_DEG = 180 / 2**15  # geohash-6 cell height: 15 latitude bits
GH6_LON_DEG = 360 / 2**15  # and width: 15 longitude bits
PHASH_BANDS = 4
BLOCKS = ("time", "place", "entity", "device", "collector", "phash", "hash")


def _keys(it: PairItem, bucket_s: int) -> dict[str, list[str]]:
    k: dict[str, list[str]] = {}
    if it.timestamp is not None:
        b = int(it.timestamp.astimezone(UTC).timestamp() // bucket_s)
        k["time"] = [str(b)]
    if it.lat is not None and it.lon is not None:
        k["place"] = [geohash(it.lat, it.lon, 6)]
    if it.entities:
        k["entity"] = sorted(it.entities)
    if it.device_id:
        k["device"] = [it.device_id]
    if it.user_id:
        k["collector"] = [it.user_id]
    if it.phash:
        h = int(it.phash, 16)
        k["phash"] = [f"{i}:{(h >> (16 * i)) & 0xFFFF:04x}" for i in range(PHASH_BANDS)]
    if it.file_hash:
        k["hash"] = [it.file_hash]
    return k


def _probe(it: PairItem, block: str, keys: list[str]) -> list[str]:
    """Keys to look up for an item: its own, plus neighbouring time buckets / geohash cells."""
    if block == "time":
        b = int(keys[0])
        return [str(b - 1), str(b), str(b + 1)]
    if block == "place" and it.lat is not None and it.lon is not None:
        return sorted(
            {
                geohash(it.lat + dy * GH6_LAT_DEG, it.lon + dx * GH6_LON_DEG, 6)
                for dy in (-1, 0, 1)
                for dx in (-1, 0, 1)
            }
        )
    return keys


def candidates(
    items: list[PairItem], blocks: Iterable[str] = BLOCKS, time_bucket_s: int = TIME_BUCKET_S
) -> dict[tuple[int, int], set[str]]:
    """Index pairs (i < j) that share at least one block, with the blocks that matched. ``time_bucket_s`` sets
    the time window (configurable per case, spec §13.5)."""
    use = set(blocks)
    keys = [_keys(it, time_bucket_s) for it in items]
    index: dict[tuple[str, str], list[int]] = defaultdict(list)
    for i, k in enumerate(keys):
        for block, vals in k.items():
            if block in use:
                for v in vals:
                    index[(block, v)].append(i)
    out: dict[tuple[int, int], set[str]] = defaultdict(set)
    for i, k in enumerate(keys):
        for block, vals in k.items():
            if block not in use:
                continue
            for v in _probe(items[i], block, vals):
                for j in index.get((block, v), ()):
                    if j > i:
                        out[(i, j)].add(block)
                    elif j < i and block in ("time", "place"):
                        out[(j, i)].add(block)  # neighbour probes are not symmetric in general
    return dict(out)


def reduction_ratio(n: int, n_candidates: int) -> float:
    total = n * (n - 1) // 2
    return 1 - n_candidates / total if total else 0.0
