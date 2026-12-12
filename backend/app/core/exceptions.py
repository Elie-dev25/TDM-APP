"""Erreurs métier et leur traduction en réponses HTTP."""
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse


class AppError(Exception):
    """Erreur métier. code = identifiant stable, ex. "invoice.duplicate_number"."""

    status_code = 400

    def __init__(self, code: str, message: str) -> None:
        self.code, self.message = code, message


class NotFound(AppError):
    status_code = 404


class Conflict(AppError):
    status_code = 409


class Forbidden(AppError):
    status_code = 403


def register_exception_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def _handle(_: Request, exc: AppError) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status_code, content={"code": exc.code, "message": exc.message}
        )
