"""Administrator login and logout.

init_auth(app) adds /login and /logout and blocks every other page
until the administrator has logged in.
"""
from datetime import timedelta

from flask import flash, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash, generate_password_hash

from db import db_cursor
from errors import AppError

MAX_ATTEMPTS = 5
LOCK_MINUTES = 5
SESSION_MINUTES = 30  # logged out after this long without activity

# Checked when the username is unknown, so both cases take the same time.
_DUMMY_HASH = generate_password_hash("not-a-real-password")

_FAILED_MESSAGE = (f"Wrong username or password. After {MAX_ATTEMPTS} wrong tries "
                   f"the account is locked for {LOCK_MINUTES} minutes.")


def _authenticate(username, password):
    """Return the admin row if the login is correct, otherwise None."""
    with db_cursor(commit=True) as cur:
        cur.execute(
            """SELECT admin_id, username, full_name, password_hash,
                      COALESCE(locked_until > now(), FALSE) AS is_locked
               FROM admin_user WHERE lower(username) = lower(%s) FOR UPDATE""",
            (username,))
        admin = cur.fetchone()

        stored = admin["password_hash"] if admin else _DUMMY_HASH
        correct = check_password_hash(stored, password)

        if admin is None or admin["is_locked"]:
            return None

        if correct:
            cur.execute("""UPDATE admin_user
                           SET failed_attempts = 0, locked_until = NULL, last_login = now()
                           WHERE admin_id = %s""", (admin["admin_id"],))
            return admin

        # Wrong password: count it, and lock the account at the limit.
        cur.execute(
            """UPDATE admin_user SET
                 failed_attempts = CASE WHEN failed_attempts + 1 >= %(max)s
                                        THEN 0 ELSE failed_attempts + 1 END,
                 locked_until = CASE WHEN failed_attempts + 1 >= %(max)s
                                     THEN now() + make_interval(mins => %(mins)s) END
               WHERE admin_id = %(id)s""",
            {"max": MAX_ATTEMPTS, "mins": LOCK_MINUTES, "id": admin["admin_id"]})
        return None


def _safe_next(target):
    """Only redirect to a page inside this website."""
    if (target and target.startswith("/") and not target.startswith("//")
            and "\\" not in target and target.isprintable()):
        return target
    return url_for("dashboard")


def login():
    if "admin_id" in session:
        return redirect(url_for("dashboard"))

    username = ""
    status = 200
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        try:
            admin = _authenticate(username, password)
        except AppError as exc:  # e.g. the database is not running
            flash(exc.message, "error")
            status = exc.status
        else:
            if admin:
                session.clear()
                session.permanent = True
                session["admin_id"] = admin["admin_id"]
                session["admin_name"] = admin["full_name"] or admin["username"]
                return redirect(_safe_next(request.args.get("next")))
            flash(_FAILED_MESSAGE, "error")
            status = 401
    return render_template("login.html", username=username), status


def logout():
    session.clear()
    flash("You have been logged out.", "success")
    return redirect(url_for("login"))


def _require_login():
    if request.endpoint in ("login", "static") or "admin_id" in session:
        return None
    wanted = request.full_path.rstrip("?") if request.method == "GET" else None
    return redirect(url_for("login", next=wanted))


def _no_cache(response):
    """Stop the Back button from showing records after logout."""
    if request.endpoint != "static":
        response.headers["Cache-Control"] = "no-store"
    return response


def init_auth(app):
    app.config.update(
        PERMANENT_SESSION_LIFETIME=timedelta(minutes=SESSION_MINUTES),
        SESSION_COOKIE_HTTPONLY=True,
        SESSION_COOKIE_SAMESITE="Lax",  # other websites cannot submit forms as you
    )
    app.add_url_rule("/login", view_func=login, methods=["GET", "POST"])
    app.add_url_rule("/logout", view_func=logout, methods=["POST"])
    app.before_request(_require_login)
    app.after_request(_no_cache)
