"""Visitors and visits."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all
from errors import AppError, ConflictError
from queries import IN_CUSTODY_PRISONERS_SQL, has_open_admission, lock_prisoner, name
from schemas import validate_visit, validate_visitor
from .base import Routes, form_error

routes = Routes()

VISITS_SQL = f"""
SELECT v.visit_id, v.visit_date, v.visit_time, v.prisoner_id, {name('p')} AS prisoner_name,
       {name('vi')} AS visitor_name, v.relation, {name('s')} AS staff_name, v.visit_status
FROM visit v
JOIN prisoner p ON p.prisoner_id = v.prisoner_id
JOIN visitor vi ON vi.visitor_id = v.visitor_id
LEFT JOIN staff s ON s.staff_id = v.staff_id
ORDER BY v.visit_date DESC, v.visit_time DESC
"""


def _visit_context():
    return dict(
        prisoners=fetch_all(IN_CUSTODY_PRISONERS_SQL),  # in custody only
        visitors=fetch_all(f"SELECT v.visitor_id, {name('v')} AS full_name, v.cnic "
                           "FROM visitor v ORDER BY full_name"),
        staff=fetch_all(f"SELECT s.staff_id, {name('s')} AS full_name, s.designation "
                        "FROM staff s ORDER BY full_name"),
    )


@routes.route("/visitors")
def visitors():
    rows = fetch_all(f"""SELECT v.visitor_id, {name('v')} AS full_name, v.cnic, v.contact_no, v.address
                         FROM visitor v ORDER BY full_name""")
    return render_template("visitors.html", visitors=rows)


@routes.route("/visitors/add", methods=("GET", "POST"))
def add_visitor():
    if request.method == "POST":
        try:
            data = validate_visitor(request.form)
            with db_cursor(commit=True,
                           unique_msg="A visitor with this CNIC is already registered.") as cur:
                cur.execute("""INSERT INTO visitor (first_name, last_name, cnic, contact_no, address)
                               VALUES (%(first_name)s, %(last_name)s, %(cnic)s,
                                       %(contact_no)s, %(address)s)""",
                            data)
        except AppError as exc:
            return form_error("visitor_form.html", exc)
        flash("Visitor registered.", "success")
        return redirect(url_for("visitors"))
    return render_template("visitor_form.html", form={})


@routes.route("/visits")
def visits():
    return render_template("visits.html", visits=fetch_all(VISITS_SQL))


@routes.route("/visits/add", methods=("GET", "POST"))
def add_visit():
    if request.method == "POST":
        try:
            data = validate_visit(request.form)
            with db_cursor(commit=True,
                           fk_msg="The selected visitor or staff member does not exist.") as cur:
                lock_prisoner(cur, data["prisoner_id"])
                if not has_open_admission(cur, data["prisoner_id"]):
                    raise ConflictError("Visits are only allowed for prisoners currently in custody.")
                cur.execute(
                    """INSERT INTO visit (prisoner_id, visitor_id, staff_id, visit_date, visit_time,
                                          relation, visit_status)
                       VALUES (%(prisoner_id)s, %(visitor_id)s, %(staff_id)s, %(visit_date)s,
                               %(visit_time)s, %(relation)s, %(visit_status)s)""", data)
        except AppError as exc:
            return form_error("visit_form.html", exc, **_visit_context())
        flash("Visit recorded.", "success")
        return redirect(url_for("visits"))
    return render_template("visit_form.html", form={}, **_visit_context())