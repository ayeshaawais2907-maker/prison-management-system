"""Admissions: list, admit (one transaction), release."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all, fetch_one
from errors import AppError, ConflictError, NotFoundError, ValidationError
from queries import (AVAILABLE_CELLS_SQL, NOT_IN_CUSTODY_PRISONERS_SQL, active_occupancy,
                     has_open_admission, lock_cell, lock_prisoner, name)
from schemas import validate_admission, validate_release
from .base import Routes, form_error

routes = Routes()

LIST_SQL = f"""
SELECT a.admission_id, a.prisoner_id, {name('p')} AS full_name, pr.prison_name, a.admission_date,
       a.admission_reason, {name('s')} AS received_by_name, a.admission_status,
       a.release_date, a.release_type
FROM prisoner_admission a
JOIN prisoner p ON p.prisoner_id = a.prisoner_id
JOIN prison pr ON pr.prison_id = a.prison_id
LEFT JOIN staff s ON s.staff_id = a.received_by
ORDER BY a.admission_date DESC, a.admission_id DESC
"""

ADMISSION_SQL = f"""
SELECT a.admission_id, a.prisoner_id, {name('p')} AS full_name, pr.prison_name, a.admission_date,
       a.admission_reason, a.release_date
FROM prisoner_admission a
JOIN prisoner p ON p.prisoner_id = a.prisoner_id
JOIN prison pr ON pr.prison_id = a.prison_id
WHERE a.admission_id = %s
"""


def _form_context():
    return dict(
        prisoners=fetch_all(NOT_IN_CUSTODY_PRISONERS_SQL),
        prisons=fetch_all("SELECT prison_id, prison_name FROM prison ORDER BY prison_name"),
        cells=fetch_all(AVAILABLE_CELLS_SQL),
        staff=fetch_all(f"SELECT s.staff_id, {name('s')} AS full_name, s.designation "
                        "FROM staff s ORDER BY full_name"),
    )


def _admit(data):
    """Check custody, check cell space, then insert admission + cell assignment
    together. Any failure rolls everything back (and releases the row locks)."""
    with db_cursor(commit=True,
                   fk_msg="The selected prison or staff member does not exist.") as cur:
        lock_prisoner(cur, data["prisoner_id"])
        if has_open_admission(cur, data["prisoner_id"]):
            raise ConflictError("This prisoner is already in custody.")

        cell = lock_cell(cur, data["cell_id"])  # FOR UPDATE
        if cell["prison_id"] != data["prison_id"]:
            raise ValidationError("The selected cell does not belong to the selected prison.")
        if cell["cell_status"] != "Available":
            raise ConflictError("That cell is not available (maintenance).")
        if active_occupancy(cur, cell["cell_id"]) >= cell["max_capacity"]:
            raise ConflictError("That cell is full.")

        cur.execute(
            """INSERT INTO prisoner_admission (prisoner_id, prison_id, received_by, admission_date,
                                               admission_reason, admission_status)
               VALUES (%(prisoner_id)s, %(prison_id)s, %(received_by)s, %(admission_date)s,
                       %(admission_reason)s, 'In Custody')""", data)
        cur.execute(
            """INSERT INTO cell_assignment (prisoner_id, cell_id, assign_date, assign_status)
               VALUES (%(prisoner_id)s, %(cell_id)s, %(admission_date)s, 'Active')""", data)


@routes.route("/admissions")
def admissions():
    return render_template("admissions.html", admissions=fetch_all(LIST_SQL))


@routes.route("/admissions/add", methods=("GET", "POST"))
def add_admission():
    if request.method == "POST":
        try:
            _admit(validate_admission(request.form))
        except AppError as exc:
            return form_error("admission_form.html", exc, **_form_context())
        flash("Prisoner admitted.", "success")
        return redirect(url_for("admissions"))
    return render_template("admission_form.html", form={}, **_form_context())


@routes.route("/admissions/<int:admission_id>/release", methods=("GET", "POST"))
def release_admission(admission_id):
    admission = fetch_one(ADMISSION_SQL, (admission_id,))
    if admission is None:
        raise NotFoundError("Admission not found.")

    if request.method == "POST":
        try:
            data = validate_release(request.form)
            _release(admission_id, data)
        except NotFoundError:
            raise
        except AppError as exc:
            return form_error("release_form.html", exc, admission=admission)
        flash("Prisoner released.", "success")
        return redirect(url_for("admissions"))

    if admission["release_date"] is not None:
        flash("This prisoner has already been released.", "error")
        return redirect(url_for("admissions"))
    return render_template("release_form.html", form={}, admission=admission)


def _release(admission_id, data):
    with db_cursor(commit=True) as cur:
        cur.execute("""SELECT admission_id, prisoner_id, admission_date, release_date
                       FROM prisoner_admission WHERE admission_id = %s FOR UPDATE""",
                    (admission_id,))
        admission = cur.fetchone()
        if admission is None:
            raise NotFoundError("Admission not found.")
        if admission["release_date"] is not None:
            raise ConflictError("This prisoner has already been released.")
        if data["release_date"] < admission["admission_date"]:
            raise ValidationError("The release date cannot be before the admission date.")

        cur.execute("""UPDATE prisoner_admission
                       SET release_date = %s, release_type = %s, admission_status = 'Released'
                       WHERE admission_id = %s""",
                    (data["release_date"], data["release_type"], admission_id))
        # end the active cell assignment (never earlier than it started)
        cur.execute("""UPDATE cell_assignment
                       SET end_date = GREATEST(assign_date, %s), assign_status = 'Ended'
                       WHERE prisoner_id = %s AND assign_status = 'Active' AND end_date IS NULL""",
                    (data["release_date"], admission["prisoner_id"]))