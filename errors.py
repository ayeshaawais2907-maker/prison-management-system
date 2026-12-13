"""Application errors, PostgreSQL error translation and Flask error pages."""
import logging

import psycopg2
from psycopg2 import errors as pg
from flask import render_template

log = logging.getLogger(__name__)


class AppError(Exception):
    """Base class for errors that carry a friendly message and an HTTP status."""

    status = 400

    def __init__(self, message, status=None):
        super().__init__(message)
        self.message = message
        if status is not None:
            self.status = status


class ValidationError(AppError):
    status = 400


class NotFoundError(AppError):
    status = 404


class ConflictError(AppError):
    """A business rule was broken (full cell, duplicate, not in custody ...)."""

    status = 409


def translate_db_error(exc, unique_msg=None, fk_msg=None):
    """Turn a psycopg2 exception into an AppError with a clear message."""
    if isinstance(exc, pg.UniqueViolation):
        return ConflictError(unique_msg or "That record already exists.")
    if isinstance(exc, pg.ForeignKeyViolation):
        return ValidationError(
            fk_msg or "A related record does not exist, or this record is still in use."
        )
    if isinstance(exc, pg.NotNullViolation):
        column = (exc.diag.column_name or "A required field").replace("_", " ")
        return ValidationError(f"{column.capitalize()} is required.")
    if isinstance(exc, pg.CheckViolation):
        rule = exc.diag.constraint_name or "unknown"
        return ValidationError(f"One of the values is not allowed by a database rule ({rule}).")
    if isinstance(exc, pg.RaiseException):  # raised by Ali's triggers
        return ConflictError(exc.diag.message_primary or "The database rejected this change.")
    if isinstance(exc, psycopg2.DataError):
        return ValidationError("A value is invalid or too long for its field.")
    if isinstance(exc, (psycopg2.OperationalError, psycopg2.InterfaceError)):
        log.error("Database unavailable: %s", exc)
        return AppError("The database is not reachable right now. Please try again.", 503)
    log.error("Unexpected database error: %s", exc, exc_info=exc)
    return AppError("An unexpected database error occurred.", 500)


def register_error_handlers(app):
    @app.errorhandler(AppError)
    def handle_app_error(exc):
        if exc.status == 404:
            return render_template("404.html"), 404
        return render_template("500.html", message=exc.message), exc.status

    @app.errorhandler(404)
    def handle_404(_exc):
        return render_template("404.html"), 404

    @app.errorhandler(500)
    def handle_500(_exc):
        return render_template("500.html"), 500