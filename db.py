"""Database access: pooled connections, dictionary rows, transaction helper.

Settings come from a local config.py (never committed) or, if that file does
not exist, from DB_HOST / DB_PORT / DB_NAME / DB_USER / DB_PASSWORD.
"""
import os
import threading
from contextlib import contextmanager

import psycopg2
from psycopg2.extras import RealDictCursor
from psycopg2.pool import ThreadedConnectionPool

from errors import NotFoundError, translate_db_error

try:
    from config_example import DB as _FILE_SETTINGS
except ImportError:
    _FILE_SETTINGS = None

_pool = None
_pool_lock = threading.Lock()


def _settings():
    if _FILE_SETTINGS:
        return dict(_FILE_SETTINGS)
    return dict(
        host=os.environ.get("DB_HOST", "localhost"),
        port=int(os.environ.get("DB_PORT", "5432")),
        dbname=os.environ.get("DB_NAME", "prison_db"),
        user=os.environ.get("DB_USER", "postgres"),
        password=os.environ.get("DB_PASSWORD", ""),
    )


def get_pool():
    global _pool
    if _pool is None:
        with _pool_lock:
            if _pool is None:
                _pool = ThreadedConnectionPool(
                    1, int(os.environ.get("DB_POOL_MAX", "10")),
                    cursor_factory=RealDictCursor, **_settings(),
                )
    return _pool


def get_db():
    """A connection whose cursors return rows as dictionaries."""
    return get_pool().getconn()


def release_db(conn):
    get_pool().putconn(conn)


def _safe_rollback(conn):
    try:
        conn.rollback()
    except psycopg2.Error:
        pass


@contextmanager
def db_cursor(commit=False, unique_msg=None, fk_msg=None):
    """Yield a cursor. With commit=True the block is ONE transaction:
    it commits at the end, or rolls back if anything raises.

    psycopg2 errors are converted to AppError (409 / 400 / 503 ...).
    """
    try:
        conn = get_db()
    except psycopg2.Error as exc:
        raise translate_db_error(exc) from exc
    try:
        with conn.cursor() as cur:
            yield cur
        if commit:
            conn.commit()
    except psycopg2.Error as exc:
        _safe_rollback(conn)
        raise translate_db_error(exc, unique_msg, fk_msg) from exc
    except BaseException:
        _safe_rollback(conn)  # also releases any FOR UPDATE row locks
        raise
    finally:
        release_db(conn)


def fetch_all(sql, params=None):
    with db_cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchall()


def fetch_one(sql, params=None):
    with db_cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchone()


def fetch_or_404(sql, params=None, what="Record"):
    row = fetch_one(sql, params)
    if row is None:
        raise NotFoundError(f"{what} not found.")
    return row
