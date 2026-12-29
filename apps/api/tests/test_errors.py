from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

from app.core.errors import AppError, install_error_handlers


class Body(BaseModel):
    name: str


def make():
    app = FastAPI()
    install_error_handlers(app)

    @app.post("/x")
    def x(b: Body):
        return b

    @app.get("/limit")
    def limit():
        raise AppError(429, "rate_limited", "Wait a bit", retry_after_seconds=30)

    @app.get("/boom")
    def boom():
        raise RuntimeError("secret sql here")

    return TestClient(app, raise_server_exceptions=False)


def test_validation_is_problem_details():
    r = make().post("/x", json={})
    j = r.json()
    assert r.status_code == 422 and j["code"] == "validation_error" and j["errors"][0]["field"] == "name"
    assert r.headers["content-type"].startswith("application/problem+json")


def test_rate_limit_has_retry_after():
    r = make().get("/limit")
    assert r.status_code == 429 and r.headers["retry-after"] == "30" and r.json()["retry_after_seconds"] == 30


def test_unhandled_never_leaks():
    r = make().get("/boom")
    assert r.status_code == 500 and "secret" not in r.text and r.json()["code"] == "internal_error"
