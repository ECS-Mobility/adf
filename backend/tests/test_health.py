"""Tests de integración de los endpoints de infraestructura (fase 1).

No requieren una BD real: la dependencia de sesión se sustituye para simular
tanto BD sana como caída, comprobando que el endpoint degrada correctamente.
"""
from fastapi.testclient import TestClient

from app.api.v1 import health as health_module
from app.db import get_session
from app.main import app


class _FakeSession:
    def __init__(self, ok: bool):
        self._ok = ok

    def execute(self, *_args, **_kwargs):
        if not self._ok:
            raise RuntimeError("db down")
        return True

    def close(self):
        pass


def _override(ok: bool):
    def _dep():
        s = _FakeSession(ok)
        try:
            yield s
        finally:
            s.close()

    return _dep


def test_health_ok():
    app.dependency_overrides[get_session] = _override(True)
    client = TestClient(app)
    r = client.get("/api/v1/health")
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "ok"
    assert body["checks"] == {"api": "ok", "db": "ok"}
    assert "X-Request-ID" in r.headers
    app.dependency_overrides.clear()


def test_health_degraded_when_db_down():
    app.dependency_overrides[get_session] = _override(False)
    client = TestClient(app)
    r = client.get("/api/v1/health")
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "degraded"
    assert body["checks"]["db"] == "error"
    app.dependency_overrides.clear()


def test_version():
    client = TestClient(app)
    r = client.get("/api/v1/version")
    assert r.status_code == 200
    body = r.json()
    assert "version" in body and "commit" in body
