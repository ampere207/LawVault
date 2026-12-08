"""Scope tokens (spec §6.2): Ed25519 JWTs minted by the API, `aud=ai-service`, `cases=[...]`, `exp ≤ 5 min`.

The AI service checks the token on entry; it never widens it. Every tool call sends the same token back to the
API, which checks it again and re-runs the user's permission.
"""

from __future__ import annotations

import base64
import json
import time
from dataclasses import dataclass
from typing import Any

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
from cryptography.hazmat.primitives.serialization import load_pem_public_key

ISSUER = "lawvault-api"
AUDIENCE = "ai-service"
TYP = "lv-scope+jwt"
MAX_LIFETIME_S = 305
LEEWAY_S = 5


class ScopeError(Exception):
    """Missing, malformed, expired or not for this service. The message is a code, never the token."""


@dataclass(frozen=True)
class Scope:
    user_id: str
    cases: tuple[str, ...]
    session_id: str
    token: str


def _b64(part: str) -> bytes:
    return base64.urlsafe_b64decode(part + "=" * (-len(part) % 4))


def load_public_key(pem: str) -> Ed25519PublicKey:
    key = load_pem_public_key(pem.encode())
    if not isinstance(key, Ed25519PublicKey):
        raise ScopeError("KEY_NOT_ED25519")
    return key


def verify(token: str, key: Ed25519PublicKey, now: float | None = None) -> Scope:
    now = time.time() if now is None else now
    try:
        h64, p64, s64 = token.split(".")
        header: dict[str, Any] = json.loads(_b64(h64))
        payload: dict[str, Any] = json.loads(_b64(p64))
        sig = _b64(s64)
    except (ValueError, json.JSONDecodeError):
        raise ScopeError("MALFORMED") from None
    if header.get("alg") != "EdDSA" or header.get("typ") != TYP:
        raise ScopeError("BAD_HEADER")
    try:
        key.verify(sig, f"{h64}.{p64}".encode())
    except InvalidSignature:
        raise ScopeError("BAD_SIGNATURE") from None
    aud = payload.get("aud")
    if payload.get("iss") != ISSUER or (aud != AUDIENCE and not (isinstance(aud, list) and AUDIENCE in aud)):
        raise ScopeError("WRONG_AUDIENCE")
    exp, iat = payload.get("exp"), payload.get("iat")
    if not isinstance(exp, int) or not isinstance(iat, int):
        raise ScopeError("NO_EXPIRY")
    if exp - iat > MAX_LIFETIME_S:
        raise ScopeError("LIFETIME_TOO_LONG")
    if now > exp + LEEWAY_S or now < iat - LEEWAY_S:
        raise ScopeError("EXPIRED")
    cases = payload.get("cases")
    if not isinstance(cases, list) or not cases or not all(isinstance(c, str) for c in cases):
        raise ScopeError("NO_CASES")
    sub, sid = payload.get("sub"), payload.get("sid")
    if not isinstance(sub, str) or not isinstance(sid, str):
        raise ScopeError("NO_SUBJECT")
    return Scope(user_id=sub, cases=tuple(cases), session_id=sid, token=token)
