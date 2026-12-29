import logging
import time
import uuid

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1 import health
from app.core.config import get_settings
from app.core.errors import install_error_handlers

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")
settings = get_settings()

app = FastAPI(title="Reelvani API", version="0.1.0", docs_url=None if settings.app_env == "production" else "/docs")
install_error_handlers(app)
app.add_middleware(
    CORSMiddleware, allow_origins=settings.cors_origins, allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH", "DELETE"], allow_headers=["Content-Type", "X-CSRF-Token"],
)


@app.middleware("http")
async def request_id_and_headers(request: Request, call_next):
    request.state.request_id = request.headers.get("X-Request-ID") or uuid.uuid4().hex
    start = time.perf_counter()
    response = await call_next(request)
    response.headers["X-Request-ID"] = request.state.request_id
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Cache-Control"] = response.headers.get("Cache-Control", "no-store")
    logging.getLogger("reelvani.access").info(
        "%s %s %s %.0fms rid=%s", request.method, request.url.path, response.status_code,
        (time.perf_counter() - start) * 1000, request.state.request_id)  # no query strings, no PII
    return response


app.include_router(health.router, prefix="/api/v1")
