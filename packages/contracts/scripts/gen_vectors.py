"""Generate shared crypto test vectors (spec §10.1, §21 "Shared crypto").

Every implementation (TS, Dart, Go, Python) must reproduce these files exactly.
Expected values are computed here and cross-checked by an independent implementation
(coreutils `sha256sum`; TS `canonicalize` in packages/lv-crypto-ts tests). Nothing is typed from memory.

Run: uv run --with rfc8785 python packages/contracts/scripts/gen_vectors.py
"""

from __future__ import annotations

import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

import rfc8785

OUT = Path(__file__).resolve().parent.parent / "test-vectors"


def pattern_bytes(length: int, modulus: int = 251) -> bytes:
    """Deterministic bytes: byte[i] = i % modulus (251 is prime, so no 256-byte period)."""
    return bytes(i % modulus for i in range(length))


def materialise(inp: dict) -> bytes:
    if inp["type"] == "utf8":
        return inp["value"].encode("utf-8")
    if inp["type"] == "repeat":
        return inp["value"].encode("utf-8") * inp["count"]
    if inp["type"] == "pattern":
        return pattern_bytes(inp["length"], inp["modulus"])
    raise ValueError(inp)


def coreutils_sha256(data: bytes) -> str:
    with tempfile.NamedTemporaryFile() as f:
        f.write(data)
        f.flush()
        return subprocess.run(["sha256sum", f.name], check=True, capture_output=True, text=True).stdout.split()[0]


SHA_CASES = [
    {"id": "empty", "input": {"type": "utf8", "value": ""}},
    {"id": "abc", "input": {"type": "utf8", "value": "abc"}},
    {"id": "nist-448-bit", "input": {"type": "utf8", "value": "abcdbcdecdefdefgefghfghighijhijkijkljklmjklmnlmnomnopnopq"}},
    {"id": "million-a", "input": {"type": "repeat", "value": "a", "count": 1_000_000}},
    {"id": "utf8-multilingual", "input": {"type": "utf8", "value": "LawVault — ಸಾಕ್ಷ್ಯ साक्ष्य ✓"}},
    {"id": "pattern-1MiB", "input": {"type": "pattern", "length": 1 << 20, "modulus": 251}},
    # Spans three 4 MiB streaming chunks with a ragged tail (spec §10.1 chunking).
    {"id": "pattern-multichunk", "input": {"type": "pattern", "length": (9 << 20) + 123, "modulus": 251}},
]

# JCS inputs are JSON *texts*; implementations parse them and must emit `canonical` byte-for-byte.
JCS_CASES = [
    ("key-order", '{"b":2,"a":1,"c":{"z":true,"y":null}}'),
    ("nested-arrays-keep-order", '{"list":[3,1,2,{"b":1,"a":2}],"empty":{},"none":[]}'),
    ("utf16-key-order", '{"\\u20ac":"euro","\\r":"cr","1":"one","\\ud83d\\ude00":"emoji","\\u0080":"ctrl","\\u00f6":"o-umlaut","\\ufb33":"hebrew"}'),
    ("string-escapes", '{"s":"tab\\tnl\\nquote\\"bs\\\\ctrl\\u000fu2028\\u2028slash/"}'),
    ("numbers-basic", '{"int":42,"neg":-7,"zero":0,"negzero":-0,"frac":4.50,"exp":1e3}'),
    ("numbers-es6-format", '{"big":1e21,"below":1e20,"tiny":1e-7,"small":0.000001,"pi":3.141592653589793,"third":0.3333333333333333}'),
    ("numbers-rfc-sample", '{"n":[333333333.33333329,1E30,4.50,2e-3,0.000000000000000000000000001]}'),
    ("literals", '{"t":true,"f":false,"n":null}'),
    ("evidence-manifest-like", '{"captureId":"0190f3a2-7c1e-7b11-9a3e-1c2d3e4f5a6b","sha256":"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad","sizeBytes":1048576,"capturedAt":{"value":"2026-03-14T09:26:53+05:30","source":"DEVICE","uncertaintySec":2},"location":null,"device":"LV-DEV-1a2b3c4d5e6f"}'),
]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sha = []
    for case in SHA_CASES:
        data = materialise(case["input"])
        digest = hashlib.sha256(data).hexdigest()
        other = coreutils_sha256(data)
        if digest != other:
            raise SystemExit(f"sha256 disagreement on {case['id']}: hashlib={digest} coreutils={other}")
        sha.append({**case, "sizeBytes": len(data), "sha256": digest})
    (OUT / "sha256.json").write_text(
        json.dumps(
            {
                "description": "SHA-256 of original bytes, lowercase hex (spec §10.1). pattern: byte[i] = i % modulus.",
                "generator": "packages/contracts/scripts/gen_vectors.py (hashlib, cross-checked with coreutils sha256sum)",
                "cases": sha,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )

    jcs = []
    for cid, text in JCS_CASES:
        canonical = rfc8785.dumps(json.loads(text)).decode("utf-8")
        jcs.append(
            {
                "id": cid,
                "input": text,
                "canonical": canonical,
                "canonicalSha256": hashlib.sha256(canonical.encode("utf-8")).hexdigest(),
            }
        )
    (OUT / "jcs.json").write_text(
        json.dumps(
            {
                "description": "RFC 8785 JSON Canonicalization Scheme. Parse `input`, canonicalize, compare bytes with `canonical`.",
                "generator": "packages/contracts/scripts/gen_vectors.py (python rfc8785, cross-checked by TS canonicalize)",
                "cases": jcs,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )
    merkle = merkle_cases()
    (OUT / "merkle.json").write_text(
        json.dumps(
            {
                "description": (
                    "RFC 6962-style Merkle trees for public anchoring (spec 9.8): leafHash = SHA-256(0x00 || leaf), "
                    "node = SHA-256(0x01 || left || right), an odd last node is promoted unchanged. Proof steps "
                    "run leaf to root; position says which side the sibling is on."
                ),
                "generator": "packages/contracts/scripts/gen_vectors.py (hashlib; TS implementations must agree)",
                "cases": merkle,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"wrote {len(sha)} sha256, {len(jcs)} jcs and {len(merkle)} merkle vectors to {OUT}")


def _h(b: bytes) -> bytes:
    return hashlib.sha256(b).digest()


def merkle_cases() -> list[dict]:
    out = []
    for n in [1, 2, 3, 5, 8]:
        leaves = [_h(b"lawvault-leaf-%d" % k) for k in range(n)]
        levels = [[_h(b"\x00" + leaf) for leaf in leaves]]
        while len(levels[-1]) > 1:
            lv = levels[-1]
            levels.append(
                [_h(b"\x01" + lv[i] + lv[i + 1]) if i + 1 < len(lv) else lv[i] for i in range(0, len(lv), 2)]
            )
        proofs = []
        for k in range(n):
            i, steps = k, []
            for lv in levels[:-1]:
                if i % 2 == 1:
                    steps.append({"sibling": lv[i - 1].hex(), "position": "left"})
                elif i + 1 < len(lv):
                    steps.append({"sibling": lv[i + 1].hex(), "position": "right"})
                i //= 2
            proofs.append(steps)
        out.append(
            {"name": f"{n} leaves", "leaves": [x.hex() for x in leaves], "root": levels[-1][0].hex(), "proofs": proofs}
        )
    return out


if __name__ == "__main__":
    main()
