"""Demo signing PKI for dossier PDFs (spec §15.2).

A self-signed "LawVault Demo CA" and one signer certificate, created on first use in DOSSIER_PKI_DIR.
The names say plainly that this is a demo CA and not a CCA-licensed one: a PDF signed with it shows the
bytes have not changed since LawVault signed them, nothing more. A real deployment swaps in a licensed DSC.
Private keys stay in that directory (0600) and are never logged or returned by the service."""

from __future__ import annotations

import datetime as dt
import os
from dataclasses import dataclass
from pathlib import Path

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.x509.oid import ExtendedKeyUsageOID, NameOID

CA_NAME = "LawVault Demo CA - not a CCA-licensed CA"
SIGNER_NAME = "LawVault Dossier Signer (demo)"


@dataclass(frozen=True)
class Pki:
    dir: Path

    @property
    def ca_cert(self) -> Path:
        return self.dir / "ca.pem"

    @property
    def signer_cert(self) -> Path:
        return self.dir / "signer.pem"

    @property
    def signer_key(self) -> Path:
        return self.dir / "signer-key.pem"


def _name(cn: str) -> x509.Name:
    return x509.Name(
        [
            x509.NameAttribute(NameOID.COMMON_NAME, cn),
            x509.NameAttribute(NameOID.ORGANIZATION_NAME, "LawVault (academic demo)"),
            x509.NameAttribute(NameOID.COUNTRY_NAME, "IN"),
        ]
    )


def _write_key(path: Path, key: ec.EllipticCurvePrivateKey) -> None:
    pem = key.private_bytes(
        serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()
    )
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "wb") as f:
        f.write(pem)


def ensure_pki(directory: str | Path | None = None) -> Pki:
    """The demo PKI in `directory` (default DOSSIER_PKI_DIR), created if any part is missing."""
    p = Pki(Path(directory or os.environ.get("DOSSIER_PKI_DIR", "/var/lib/lawvault/dossier-pki")))
    if p.ca_cert.exists() and p.signer_cert.exists() and p.signer_key.exists():
        return p
    p.dir.mkdir(parents=True, exist_ok=True)
    now = dt.datetime.now(dt.UTC)
    ca_key = ec.generate_private_key(ec.SECP256R1())
    ca = (
        x509.CertificateBuilder()
        .subject_name(_name(CA_NAME))
        .issuer_name(_name(CA_NAME))
        .public_key(ca_key.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(now - dt.timedelta(minutes=5))
        .not_valid_after(now + dt.timedelta(days=3650))
        .add_extension(x509.BasicConstraints(ca=True, path_length=0), critical=True)
        .add_extension(
            x509.KeyUsage(
                digital_signature=False,
                content_commitment=False,
                key_encipherment=False,
                data_encipherment=False,
                key_agreement=False,
                key_cert_sign=True,
                crl_sign=True,
                encipher_only=False,
                decipher_only=False,
            ),
            critical=True,
        )
        .add_extension(x509.SubjectKeyIdentifier.from_public_key(ca_key.public_key()), critical=False)
        .sign(ca_key, hashes.SHA256())
    )
    key = ec.generate_private_key(ec.SECP256R1())
    cert = (
        x509.CertificateBuilder()
        .subject_name(_name(SIGNER_NAME))
        .issuer_name(ca.subject)
        .public_key(key.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(now - dt.timedelta(minutes=5))
        .not_valid_after(now + dt.timedelta(days=1825))
        .add_extension(x509.BasicConstraints(ca=False, path_length=None), critical=True)
        .add_extension(
            x509.KeyUsage(
                digital_signature=True,
                content_commitment=True,
                key_encipherment=False,
                data_encipherment=False,
                key_agreement=False,
                key_cert_sign=False,
                crl_sign=False,
                encipher_only=False,
                decipher_only=False,
            ),
            critical=True,
        )
        .add_extension(x509.ExtendedKeyUsage([ExtendedKeyUsageOID.EMAIL_PROTECTION]), critical=False)
        .add_extension(
            x509.AuthorityKeyIdentifier.from_issuer_public_key(ca_key.public_key()), critical=False
        )
        .sign(ca_key, hashes.SHA256())
    )
    # The CA key is not kept: the demo CA issues exactly one signer, and nothing else can be issued later.
    _write_key(p.signer_key, key)
    p.signer_cert.write_bytes(cert.public_bytes(serialization.Encoding.PEM))
    p.ca_cert.write_bytes(ca.public_bytes(serialization.Encoding.PEM))
    return p
