"""FastAPI application entrypoint for ReelVani."""
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1 import health as health_v1
from app.core.config import get_settings
from app.core.errors import install_error_handlers
from app.core.logging import configure_logging
from app.core.middleware import BrotliOrGZipMiddleware, RequestContextAndTimingMiddleware
from app.core.redis import close_redis
from app.db.session import dispose_engines
from app.routers import health as root_health

settings = get_settings()
configure_logging(settings.log_level)


@asynccontextmanager
async def lifespan(_app: FastAPI) -> AsyncIterator[None]:
    yield
    await close_redis()
    await dispose_engines()


app = FastAPI(
    title="Reelvani API",
    version="0.1.0",
    docs_url=None if settings.app_env == "production" else "/docs",
    redoc_url=None if settings.app_env == "production" else "/redoc",
    lifespan=lifespan,
)

install_error_handlers(app)

app.add_middleware(BrotliOrGZipMiddleware)
app.add_middleware(RequestContextAndTimingMiddleware)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH", "DELETE"],
    allow_headers=["Content-Type", "Authorization", "X-CSRF-Token", "X-Request-ID"],
)

app.include_router(root_health.router)
app.include_router(health_v1.router, prefix="/api/v1")
