"""FastAPI application entrypoint for ReelVani."""
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import APIRouter, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.openapi.utils import get_openapi

from app.api.v1 import health as health_v1
from app.core.config import get_settings
from app.core.errors import ApiErrorResponse, ErrorCode, FieldError, install_error_handlers
from app.core.logging import configure_logging
from app.core.middleware import BrotliOrGZipMiddleware, RequestContextAndTimingMiddleware
from app.core.redis import close_redis
from app.core.sentry_init import init_sentry
from app.db.session import dispose_engines
from app.routers import admin_ai as admin_ai_router
from app.routers import admin_api as admin_api_router
from app.routers import assets as assets_router
from app.routers import audio as audio_router
from app.routers import auth as auth_router
from app.routers import billing as billing_router
from app.routers import health as root_health
from app.routers import jobs as jobs_router
from app.routers import local_storage as local_storage_router
from app.routers import marketing as marketing_router
from app.routers import metrics as metrics_router
from app.routers import mobile as mobile_router
from app.routers import onboarding as onboarding_router
from app.routers import policy as policy_router
from app.routers import projects as projects_router
from app.routers import render as render_router
from app.routers import tickets as tickets_router

settings = get_settings()
configure_logging(settings.log_level)
init_sentry(settings.sentry_dsn, settings.app_env)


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
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE"],
    allow_headers=[
        "Content-Type",
        "Authorization",
        "X-Business-Id",
        "X-CSRF-Token",
        "X-Request-ID",
        "X-App-Version",
        "Idempotency-Key",
        "If-None-Match",
    ],
)

# Canonical /v1 mobile-ready API prefix.
v1_router = APIRouter(prefix="/v1")
for _r in (
    auth_router.router,
    onboarding_router.router,
    assets_router.router,
    jobs_router.router,
    admin_ai_router.router,
    projects_router.router,
    policy_router.router,
    audio_router.router,
    render_router.router,
    billing_router.router,
    mobile_router.router,
    tickets_router.router,
    marketing_router.router,
):
    v1_router.include_router(_r)

app.include_router(root_health.router)
app.include_router(metrics_router.router)
app.include_router(health_v1.router, prefix="/api/v1")
app.include_router(v1_router)
app.include_router(admin_api_router.router)

# Root mounts retained for backward compatibility with existing web/smoke callers.
app.include_router(auth_router.router, include_in_schema=False)
app.include_router(onboarding_router.router, include_in_schema=False)
app.include_router(assets_router.router, include_in_schema=False)
app.include_router(assets_router.share_router)
app.include_router(jobs_router.router, include_in_schema=False)
app.include_router(admin_ai_router.router, include_in_schema=False)
app.include_router(projects_router.router, include_in_schema=False)
app.include_router(policy_router.router, include_in_schema=False)
app.include_router(audio_router.router, include_in_schema=False)
app.include_router(render_router.router, include_in_schema=False)
app.include_router(billing_router.router, include_in_schema=False)
app.include_router(mobile_router.router, include_in_schema=False)
app.include_router(tickets_router.router, include_in_schema=False)
app.include_router(marketing_router.router, include_in_schema=False)
app.include_router(local_storage_router.router)


def _custom_openapi() -> dict:
    if app.openapi_schema:
        return app.openapi_schema
    schema = get_openapi(
        title=app.title,
        version=app.version,
        routes=app.routes,
    )
    comps = schema.setdefault("components", {}).setdefault("schemas", {})
    comps["ErrorCode"] = {
        "title": "ErrorCode",
        "type": "string",
        "enum": [code.value for code in ErrorCode],
    }
    comps["FieldError"] = FieldError.model_json_schema(
        ref_template="#/components/schemas/{model}"
    )
    api_err_schema = ApiErrorResponse.model_json_schema(
        ref_template="#/components/schemas/{model}"
    )
    api_err_schema.pop("$defs", None)
    comps["ApiErrorResponse"] = api_err_schema
    app.openapi_schema = schema
    return schema


app.openapi = _custom_openapi  # type: ignore[method-assign]
