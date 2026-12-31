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
from app.routers import admin_ai as admin_ai_router
from app.routers import assets as assets_router
from app.routers import audio as audio_router
from app.routers import auth as auth_router
from app.routers import health as root_health
from app.routers import jobs as jobs_router
from app.routers import local_storage as local_storage_router
from app.routers import onboarding as onboarding_router
from app.routers import policy as policy_router
from app.routers import projects as projects_router
from app.routers import render as render_router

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
    allow_headers=["Content-Type", "Authorization", "X-Business-Id", "X-CSRF-Token", "X-Request-ID"],
)

app.include_router(root_health.router)
app.include_router(health_v1.router, prefix="/api/v1")
app.include_router(auth_router.router)
app.include_router(onboarding_router.router)
app.include_router(assets_router.router)
app.include_router(assets_router.share_router)
app.include_router(jobs_router.router)
app.include_router(admin_ai_router.router)
app.include_router(projects_router.router)
app.include_router(policy_router.router)
app.include_router(audio_router.router)
app.include_router(render_router.router)
app.include_router(local_storage_router.router)
