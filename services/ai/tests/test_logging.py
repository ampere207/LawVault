from lawvault_ai.common.logging import redact


def test_redacts_secrets_and_content() -> None:
    event = {
        "event": "job started",
        "token": "eyJ.secret",
        "dek": "k3y",
        "content": "evidence",
        "job_id": "j1",
    }
    out = redact(None, "info", event)
    assert out["token"] == "[REDACTED]"
    assert out["dek"] == "[REDACTED]"
    assert out["content"] == "[REDACTED]"
    assert out["job_id"] == "j1"
