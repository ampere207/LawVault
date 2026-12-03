"""Synthetic Indian case generator v2 (spec §22.2 datasets; P1.7 metadata, P2.4 simulated content signals).

Ground truth comes from how each item was generated (which case, which phase of the incident, which capturing
source), never from the metadata rule being evaluated. Observed metadata is then degraded with noise that mirrors
the BlockFECS stress tests (paper §3.1.1: missing fields, near misses, deceptive similarity, adversarial noise).

Label assignment rules (documented in docs/evaluation/E1-baseline-blockfecs.md):
  DUPLICATE      the same bytes uploaded twice (identical SHA-256).
  RELATED        same case, same core moment, same capturing source (one device/person recording the incident).
  SUPPLEMENTARY  same case but a different source of the core moment, or a different phase (approach, escape
                 route, aftermath, follow-up): a real but weaker link that merits review.
  UNRELATED      different cases, including decoys planted with overlapping metadata.

v2 adds *simulated* content-analysis outputs per item (media type, extracted entities, object classes, OCR /
transcript tokens, 64-bit pHash) drawn from a second random stream, so the metadata — and therefore the P1.7
baseline numbers — are byte-identical to v1 for the same seed. These are stand-ins for what the P2.3 pipelines
extract, with documented noise (missed mentions, OCR corruption, shared template-wide entities, look-alike
backgrounds for decoys from the same fixed camera); they are not rendered media.
"""

from __future__ import annotations

import hashlib
import json
import math
import random
from dataclasses import asdict, dataclass, field
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any

LABELS = ("DUPLICATE", "RELATED", "SUPPLEMENTARY", "UNRELATED")


@dataclass(frozen=True)
class Template:
    name: str
    centre: tuple[float, float]  # lat, lon
    city_radius_m: float
    source_kinds: tuple[str, ...]
    phase_minutes: tuple[int, int]  # how long after the incident follow-up phases happen
    phase_distance_m: tuple[int, int]


TEMPLATES = (
    Template(
        "hit-and-run, Mysuru ring road",
        (12.2958, 76.6394),
        6000,
        ("junction CCTV", "dashcam", "witness phone", "vehicle telematics", "officer phone"),
        (5, 90),
        (80, 4000),
    ),
    Template(
        "chain-snatching, Bengaluru market street",
        (12.9716, 77.5946),
        8000,
        ("shop CCTV", "witness phone", "traffic camera", "officer phone"),
        (3, 60),
        (60, 2500),
    ),
    Template(
        "UPI cyber-fraud, Mysuru",
        (12.3100, 76.6550),
        7000,
        ("victim phone", "ATM CCTV", "bank server log", "officer phone"),
        (10, 600),
        (200, 9000),
    ),
)


@dataclass(frozen=True)
class Profile:
    """Noise knobs. `paper` mirrors BlockFECS §3.1.1; `clean` has none."""

    missing_p: float = 0.0  # per contextual field (time, location, device, user)
    near_miss_p: float = 0.0  # shift time 4–6 min and location 31–50 m
    adversarial_p: float = 0.0  # spoofed device id or tampered timestamp
    decoys_per_case: int = 0  # unrelated records with overlapping metadata
    gps_sigma_m: float = 0.0
    clock_skew_s: float = 0.0
    duplicate_p: float = 0.08


PROFILES = {
    "clean": Profile(),
    "paper": Profile(
        missing_p=0.20,
        near_miss_p=0.15,
        adversarial_p=0.05,
        decoys_per_case=2,
        gps_sigma_m=5.0,
        clock_skew_s=45.0,
    ),
}


@dataclass
class Item:
    evidence_id: str
    case_id: str
    template: str
    phase: str  # "core" or "phase-<n>" or "decoy"
    source_id: str  # the capturing source (ground truth for RELATED)
    content_id: str  # identical for duplicates
    timestamp: str | None
    lat: float | None
    lon: float | None
    device_id: str | None
    user_id: str | None
    file_hash: str
    noise: list[str] = field(default_factory=list)
    # v2 simulated content signals (what P2.3 would extract)
    media_type: str = "image"
    entities: list[str] = field(default_factory=list)  # "TYPE:normalised value"
    objects: list[str] = field(default_factory=list)
    text: str = ""
    phash: str | None = None  # 16 hex digits


def _offset(lat: float, lon: float, metres: float, bearing: float) -> tuple[float, float]:
    d_lat = metres * math.cos(bearing) / 111_320
    d_lon = metres * math.sin(bearing) / (111_320 * math.cos(math.radians(lat)))
    return lat + d_lat, lon + d_lon


def generate(seed: int = 7, profile: str = "paper", cases_per_template: int = 4) -> list[Item]:
    rng = random.Random(seed)
    prof = PROFILES[profile]
    items: list[Item] = []
    n = 0
    officers = [
        f"officer-{i:02d}" for i in range(6)
    ]  # officers attend several cases (shared user/device ids)

    def new_id() -> str:
        nonlocal n
        n += 1
        return f"EV-{n:04d}"

    base = datetime(2026, 3, 1, tzinfo=UTC)
    content = _Content(seed)
    for t_i, tpl in enumerate(TEMPLATES):
        for c in range(cases_per_template):
            case_id = f"CASE-{t_i + 1}{c + 1:02d}"
            t0 = base + timedelta(days=rng.randint(0, 200), minutes=rng.randint(6 * 60, 23 * 60))
            p0 = _offset(*tpl.centre, rng.uniform(0, tpl.city_radius_m), rng.uniform(0, 2 * math.pi))
            officer = rng.choice(officers)
            content.new_case(case_id, t_i)
            first = len(items)
            # Core moment: 2–4 sources, each recording 1–3 items within ~2 min and ~20 m.
            kinds = rng.sample([k for k in tpl.source_kinds if k != "officer phone"], k=rng.randint(2, 3))
            for s_i, kind in enumerate(kinds):
                src = f"{case_id}-core-{s_i}"
                device, user = f"dev-{src}", f"user-{src}"
                spot = _offset(*p0, rng.uniform(0, 15), rng.uniform(0, 2 * math.pi))
                for _ in range(rng.randint(1, 3)):
                    ts = t0 + timedelta(seconds=rng.uniform(-60, 90))
                    loc = _offset(*spot, rng.uniform(0, 6), rng.uniform(0, 2 * math.pi))
                    items.append(_item(new_id(), case_id, tpl.name, "core", src, kind, ts, loc, device, user))
            # Follow-up phases: officer at the scene later, escape route, aftermath, other witnesses.
            for ph in range(rng.randint(2, 4)):
                kind = rng.choice(tpl.source_kinds)
                is_officer = kind == "officer phone"
                src = f"{case_id}-phase-{ph}"
                device = f"dev-{officer}" if is_officer else f"dev-{src}"
                user = officer if is_officer else f"user-{src}"
                ts = t0 + timedelta(minutes=rng.uniform(*tpl.phase_minutes))
                loc = _offset(*p0, rng.uniform(*tpl.phase_distance_m), rng.uniform(0, 2 * math.pi))
                for _ in range(rng.randint(1, 2)):
                    ts_i = ts + timedelta(seconds=rng.uniform(0, 60))
                    items.append(
                        _item(new_id(), case_id, tpl.name, f"phase-{ph}", src, kind, ts_i, loc, device, user)
                    )
            for it in items[first:]:
                content.fill(it, case_id, t_i)
            # Decoys: unrelated records that overlap the core moment in time/place (and sometimes device).
            core = [i for i in items if i.case_id == case_id and i.phase == "core"]
            for d in range(prof.decoys_per_case):
                like = rng.choice(core)
                assert like.timestamp is not None and like.lat is not None and like.lon is not None
                ts = datetime.fromisoformat(like.timestamp) + timedelta(seconds=rng.uniform(-150, 150))
                loc = _offset(like.lat, like.lon, rng.uniform(0, 25), rng.uniform(0, 2 * math.pi))
                same_cam = rng.random() < 0.5  # a fixed camera records an unrelated event nearby
                device = like.device_id if same_cam else f"dev-decoy-{case_id}-{d}"
                items.append(
                    _item(
                        new_id(),
                        f"DECOY-{case_id}-{d}",
                        "decoy",
                        "decoy",
                        f"decoy-{case_id}-{d}",
                        "decoy",
                        ts,
                        loc,
                        device,
                        f"user-decoy-{case_id}-{d}",
                    )
                )
                content.fill_decoy(items[-1], like, same_cam, case_id, t_i)
    # Duplicates: the same bytes uploaded again (same capture metadata, possibly by another officer).
    for it in list(items):
        if it.phase != "decoy" and rng.random() < prof.duplicate_p:
            dup = Item(**{**asdict(it), "evidence_id": new_id(), "noise": []})
            if rng.random() < 0.5:
                dup.user_id = rng.choice(officers)
                dup.noise.append("re-uploaded by another user")
            items.append(dup)
    _apply_noise(items, prof, rng)
    return items


def _item(
    eid: str,
    case_id: str,
    tpl: str,
    phase: str,
    src: str,
    kind: str,
    ts: datetime,
    loc: tuple[float, float],
    device: str,
    user: str,
) -> Item:
    content = f"{eid}:{kind}"
    return Item(
        evidence_id=eid,
        case_id=case_id,
        template=tpl,
        phase=phase,
        source_id=src,
        content_id=content,
        timestamp=ts.isoformat(),
        lat=round(loc[0], 7),
        lon=round(loc[1], 7),
        device_id=device,
        user_id=user,
        file_hash=hashlib.sha256(content.encode()).hexdigest(),
    )


def _apply_noise(items: list[Item], prof: Profile, rng: random.Random) -> None:
    skew: dict[str, float] = {}
    for it in items:
        if it.device_id and prof.clock_skew_s:
            s = skew.setdefault(it.device_id, rng.uniform(-prof.clock_skew_s, prof.clock_skew_s))
            it.timestamp = _shift(it.timestamp, s)
        if prof.gps_sigma_m and it.lat is not None and it.lon is not None:
            it.lat, it.lon = _offset(
                it.lat, it.lon, abs(rng.gauss(0, prof.gps_sigma_m)), rng.uniform(0, 6.283)
            )
        if rng.random() < prof.near_miss_p:
            it.timestamp = _shift(it.timestamp, rng.choice((-1, 1)) * rng.uniform(240, 360))
            if it.lat is not None and it.lon is not None:
                it.lat, it.lon = _offset(it.lat, it.lon, rng.uniform(31, 50), rng.uniform(0, 6.283))
            it.noise.append("near miss")
        if rng.random() < prof.adversarial_p:
            if rng.random() < 0.5:
                it.device_id = f"spoofed-{rng.randrange(10**6):06d}"
                it.noise.append("spoofed device id")
            else:
                it.timestamp = _shift(it.timestamp, rng.choice((-1, 1)) * rng.uniform(3600, 6 * 3600))
                it.noise.append("tampered timestamp")
        for f in ("timestamp", "location", "device_id", "user_id"):
            if rng.random() < prof.missing_p:
                if f == "location":
                    it.lat = it.lon = None
                else:
                    setattr(it, f, None)
                it.noise.append(f"missing {f}")


MEDIA = {
    "junction CCTV": "video",
    "shop CCTV": "video",
    "traffic camera": "video",
    "ATM CCTV": "video",
    "dashcam": "video",
    "vehicle telematics": "document",
    "bank server log": "document",
    "victim phone": "image",
    "officer phone": "image",
}
WORDS = (
    (
        "ring",
        "road",
        "junction",
        "vehicle",
        "speed",
        "injured",
        "lane",
        "signal",
        "bike",
        "car",
        "hospital",
        "skid",
        "headlight",
        "towards",
        "flyover",
        "accident",
    ),
    (
        "market",
        "street",
        "chain",
        "gold",
        "woman",
        "snatched",
        "bike",
        "helmet",
        "shop",
        "crowd",
        "running",
        "pillion",
        "necklace",
        "towards",
        "lane",
        "theft",
    ),
    (
        "upi",
        "payment",
        "otp",
        "bank",
        "account",
        "transfer",
        "refund",
        "call",
        "link",
        "fraud",
        "screenshot",
        "kyc",
        "wallet",
        "debited",
        "rupees",
        "complaint",
    ),
)
OBJECTS = (
    ("car", "motorcycle", "truck", "bus", "person", "traffic light", "bicycle"),
    ("person", "motorcycle", "handbag", "car", "bicycle", "umbrella"),
    ("person", "cell phone", "laptop", "car", "motorcycle"),
)
# Mention probability of the case's key entities by capturing source (camera-like sources see plates, phone-like
# sources carry phone numbers / UPI ids).
PLATE_P = {
    "junction CCTV": 0.5,
    "traffic camera": 0.55,
    "dashcam": 0.6,
    "vehicle telematics": 0.7,
    "shop CCTV": 0.35,
    "officer phone": 0.45,
    "witness phone": 0.3,
    "ATM CCTV": 0.1,
}
PHONE_P = {"victim phone": 0.7, "bank server log": 0.65, "officer phone": 0.4, "witness phone": 0.25}
STATES = ("KA", "KA", "KA", "MH", "TN", "AP")


class _Content:
    """Simulated P2.3 outputs; its own random stream keeps the v1 metadata unchanged."""

    def __init__(self, seed: int) -> None:
        self.rng = random.Random(seed * 7919 + 1)
        self.case: dict[str, dict[str, Any]] = {}
        self.src_hash: dict[str, int] = {}
        # Template-wide entities that show up across unrelated cases (city bus, bank helpline).
        self.common = ("PLATE:" + self._plate(), "PLATE:" + self._plate(), "PHONE:+918001234567")

    def _plate(self) -> str:
        r = self.rng
        return (
            f"{r.choice(STATES)}{r.randint(1, 70):02d}{r.choice('ABCDEFGHJKMNPRSTUVWXYZ')}"
            f"{r.choice('ABCDEFGHJKMNPRSTUVWXYZ')}{r.randint(1, 9999):04d}"
        )

    def _phone(self) -> str:
        return f"+91{self.rng.choice('6789')}{self.rng.randint(0, 10**9 - 1):09d}"

    def new_case(self, case_id: str, t_i: int) -> None:
        r = self.rng
        ents = {"plate": "PLATE:" + self._plate(), "phone": "PHONE:" + self._phone()}
        if t_i == 2:
            ents["upi"] = (
                f"UPI:{r.choice(('ravi', 'anil', 'suresh', 'kiran'))}{r.randint(10, 999)}@ok{r.choice(('axis', 'sbi', 'hdfc'))}"
            )
        self.case[case_id] = {"ents": ents, "place": f"place{r.randint(100, 999)}"}

    def _corrupt(self, ent: str) -> str:
        kind, value = ent.split(":", 1)
        i = self.rng.randrange(len(value))
        return f"{kind}:{value[:i]}{self.rng.choice('0123456789XO')}{value[i + 1 :]}"

    def _mention(self, ent: str, p: float, out: list[str]) -> None:
        if self.rng.random() < p:
            out.append(self._corrupt(ent) if self.rng.random() < 0.2 else ent)  # OCR / ASR errors

    def _phash(self, base: int, flips: int) -> str:
        h = base
        for b in self.rng.sample(range(64), flips):
            h ^= 1 << b
        return f"{h:016x}"

    def _kind(self, it: Item) -> str:
        return it.content_id.split(":", 1)[1]

    def fill(self, it: Item, case_id: str, t_i: int) -> None:
        r, kind = self.rng, self._kind(it)
        it.media_type = MEDIA.get(kind, r.choice(("image", "video", "audio")))
        c = self.case[case_id]
        ents: list[str] = []
        self._mention(c["ents"]["plate"], PLATE_P.get(kind, 0.2), ents)
        self._mention(c["ents"]["phone"], PHONE_P.get(kind, 0.15), ents)
        if "upi" in c["ents"]:
            self._mention(c["ents"]["upi"], PHONE_P.get(kind, 0.15), ents)
        if r.random() < 0.25:
            ents.append(self.common[2] if t_i == 2 else r.choice(self.common[:2]))
        self._common(it, ents, t_i, c["place"] if r.random() < 0.5 else None)
        if it.media_type in ("image", "video"):
            if it.source_id not in self.src_hash:
                self.src_hash[it.source_id] = r.getrandbits(64)
            it.phash = self._phash(self.src_hash[it.source_id], r.randint(0, 6))

    def fill_decoy(self, it: Item, like: Item, same_cam: bool, case_id: str, t_i: int) -> None:
        r = self.rng
        it.media_type = like.media_type if same_cam else r.choice(("image", "video", "audio"))
        ents: list[str] = []
        self._mention("PLATE:" + self._plate(), 0.4, ents)
        self._mention("PHONE:" + self._phone(), 0.2, ents)
        if r.random() < 0.1:  # the same car happens to pass both events
            ents.append(self.case[case_id]["ents"]["plate"])
        if r.random() < 0.25:
            ents.append(self.common[2] if t_i == 2 else r.choice(self.common[:2]))
        self._common(it, ents, t_i, self.case[case_id]["place"] if r.random() < 0.3 else None)
        if it.media_type in ("image", "video"):
            base = self.src_hash.get(like.source_id) if same_cam else None
            # A fixed camera recording another event: same background, so a nearby pHash.
            it.phash = (
                self._phash(base, r.randint(6, 16)) if base is not None else f"{r.getrandbits(64):016x}"
            )

    def _common(self, it: Item, ents: list[str], t_i: int, place: str | None) -> None:
        r = self.rng
        it.entities = sorted(set(ents))
        if it.media_type in ("image", "video"):
            it.objects = sorted(set(r.sample(OBJECTS[t_i], k=r.randint(1, 3))))
        words = r.sample(WORDS[t_i], k=r.randint(3, 8))
        if place:
            words.append(place)
        words += [e.split(":", 1)[1] for e in it.entities]
        r.shuffle(words)
        it.text = " ".join(words)


def _shift(ts: str | None, seconds: float) -> str | None:
    return None if ts is None else (datetime.fromisoformat(ts) + timedelta(seconds=seconds)).isoformat()


def true_label(a: Item, b: Item) -> str:
    if a.content_id == b.content_id:
        return "DUPLICATE"
    if a.case_id != b.case_id:
        return "UNRELATED"
    if a.phase == "core" and b.phase == "core" and a.source_id == b.source_id:
        return "RELATED"
    return "SUPPLEMENTARY"


def write(items: list[Item], out_dir: Path, meta: dict[str, Any]) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    with (out_dir / "items.jsonl").open("w", encoding="utf-8") as f:
        for it in items:
            f.write(json.dumps(asdict(it)) + "\n")
    with (out_dir / "pairs.csv").open("w", encoding="utf-8") as f:
        f.write("a,b,label\n")
        for i, a in enumerate(items):
            for b in items[i + 1 :]:
                f.write(f"{a.evidence_id},{b.evidence_id},{true_label(a, b)}\n")
    (out_dir / "meta.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
