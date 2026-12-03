from fastapi.testclient import TestClient

from lawvault_ai.main import app


def test_health_reports_ok() -> None:
    res = TestClient(app).get("/health")
    assert res.status_code == 200
    assert res.json() == {"status": "ok", "service": "ai", "version": "0.1.0"}


def test_internal_service_exposes_no_public_docs() -> None:
    client = TestClient(app)
    assert client.get("/docs").status_code == 404
    assert client.get("/openapi.json").status_code == 404
