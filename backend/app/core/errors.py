from fastapi import Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException


class ApiError(Exception):
    """Raise this from services. Turned into {"error": {...}} by the handler below."""

    def __init__(self, status: int, code: str, message: str, retry_after: int | None = None):
        self.status = status
        self.code = code
        self.message = message
        self.retry_after = retry_after


def not_found(what: str = "Record") -> ApiError:
    return ApiError(404, "NOT_FOUND", f"{what} not found")


def forbidden(message: str = "You are not allowed to do this") -> ApiError:
    return ApiError(403, "FORBIDDEN", message)


def conflict(code: str, message: str) -> ApiError:
    return ApiError(409, code, message)


def bad_request(code: str, message: str) -> ApiError:
    return ApiError(400, code, message)


def _body(request: Request, code: str, message: str, extra: dict | None = None) -> dict:
    err = {"code": code, "message": message, "request_id": getattr(request.state, "request_id", None)}
    if extra:
        err.update(extra)
    return {"error": err}


async def api_error_handler(request: Request, exc: ApiError):
    extra = {"retry_after_seconds": exc.retry_after} if exc.retry_after else None
    return JSONResponse(_body(request, exc.code, exc.message, extra), status_code=exc.status)


async def http_error_handler(request: Request, exc: StarletteHTTPException):
    codes = {401: "UNAUTHENTICATED", 403: "FORBIDDEN", 404: "NOT_FOUND", 405: "METHOD_NOT_ALLOWED"}
    return JSONResponse(
        _body(request, codes.get(exc.status_code, "HTTP_ERROR"), str(exc.detail)), status_code=exc.status_code
    )


async def validation_error_handler(request: Request, exc: RequestValidationError):
    fields = []
    for e in exc.errors():
        loc = ".".join(str(x) for x in e["loc"] if x != "body")
        fields.append({"field": loc, "message": e["msg"]})
    return JSONResponse(
        _body(request, "VALIDATION_ERROR", "Some fields are not valid", {"fields": fields}), status_code=422
    )


async def unexpected_error_handler(request: Request, exc: Exception):
    import logging

    logging.getLogger("needora").exception("Unhandled error", exc_info=exc)
    return JSONResponse(_body(request, "SERVER_ERROR", "Something went wrong. Please try again."), status_code=500)
