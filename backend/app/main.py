import logging
import time
import uuid
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.ai import classifier
from app.api.v1 import admin, admin_ai, ai, auth, files, jobs, me, payments, pro, public, support, ws
from app.core import errors
from app.core.config import settings
from app.core.realtime import hub
import app.services.events  # noqa: F401  registers the after-commit hooks

logging.basicConfig(level=settings.log_level, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
log = logging.getLogger("needora")


@asynccontextmanager
async def lifespan(_app: FastAPI):
    hub.bind_loop()
    classifier.is_ready()  # load the model now, not on the first customer request
    log.info("Needora API started (%s, auth=%s, storage=%s)", settings.app_env, settings.auth_mode, settings.storage_mode)
    yield


app = FastAPI(title="Needora API", version="1.0.0", lifespan=lifespan,
              docs_url="/docs" if settings.app_env != "production" else None)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.middleware("http")
async def request_id(request: Request, call_next):
    rid = request.headers.get("x-request-id") or uuid.uuid4().hex[:12]
    request.state.request_id = rid
    started = time.time()
    response = await call_next(request)
    response.headers["X-Request-ID"] = rid
    # no query strings in logs, they can hold phone numbers
    log.info("%s %s %s %dms", request.method, request.url.path, response.status_code, (time.time() - started) * 1000)
    return response


app.add_exception_handler(errors.ApiError, errors.api_error_handler)
app.add_exception_handler(StarletteHTTPException, errors.http_error_handler)
app.add_exception_handler(RequestValidationError, errors.validation_error_handler)
app.add_exception_handler(Exception, errors.unexpected_error_handler)

API = "/api/v1"
for module in (auth, me, public, files, payments, jobs, pro, support, admin, admin_ai, ai, ws):
    app.include_router(module.router, prefix=API)

static_dir = Path(__file__).resolve().parents[1] / "static"
static_dir.mkdir(exist_ok=True)
app.mount("/static", StaticFiles(directory=static_dir), name="static")


@app.get("/health")
def health():
    return {"status": "ok", "env": settings.app_env}
