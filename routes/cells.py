"""Prisons and cells: lists, add cell, assign prisoner to a cell."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all
from errors import AppError, ConflictError
from queries import (AVAILABLE_CELLS_SQL, CELL_OCCUPANCY_SQL, IN_CUSTODY_PRISONERS_SQL,
                     active_occupancy, has_open_admission, lock_cell, lock_prisoner)
from schemas import validate_cell, validate_cell_assignment
from .base import Routes, form_error

routes = Routes()


def _prisons():
    return fetch_all("SELECT prison_id, prison_name FROM prison ORDER BY prison_name")


def _assign_context():
    return dict(prisoners=fetch_all(IN_CUSTODY_PRISONERS_SQL), cells=fetch_all(AVAILABLE_CELLS_SQL))


@routes.route("/prisons")
def prisons():
    rows = fetch_all("""SELECT prison_id, prison_name, loc AS location, prison_type, capacity,
                               contact_no, established_date
                        FROM prison ORDER BY prison_name""")
    return render_template("prisons.html", prisons=rows)


@routes.route("/cells")
def cells():
    rows = fetch_all("SELECT * FROM (" + CELL_OCCUPANCY_SQL + ") t ORDER BY prison_name, cell_no")
    return render_template("cells.html", cells=rows)


@routes.route("/cells/add", methods=("GET", "POST"))
def add_cell():
    if request.method == "POST":
        try:
            data = validate_cell(request.form)
            with db_cursor(commit=True,
                           unique_msg="That cell number already exists in this prison.",
                           fk_msg="The selected prison does not exist.") as cur:
                cur.execute(
                    """INSERT INTO cell (prison_id, cell_no, cell_type, max_capacity, cell_status)
                       VALUES (%(prison_id)s, %(cell_no)s, %(cell_type)s, %(max_capacity)s,
                               %(cell_status)s)""", data)
        except AppError as exc:
            return form_error("cell_form.html", exc, prisons=_prisons())
        flash("Cell added.", "success")
        return redirect(url_for("cells"))
    return render_template("cell_form.html", form={}, prisons=_prisons())


@routes.route("/cells/assign", methods=("GET", "POST"))
def assign_cell():
    if request.method == "POST":
        try:
            _assign(validate_cell_assignment(request.form))
        except AppError as exc:
            return form_error("cell_assign_form.html", exc, **_assign_context())
        flash("Cell assigned.", "success")
        return redirect(url_for("cells"))
    return render_template("cell_assign_form.html", form={}, **_assign_context())


def _assign(data):
    with db_cursor(commit=True) as cur:
        lock_prisoner(cur, data["prisoner_id"])
        if not has_open_admission(cur, data["prisoner_id"]):
            raise ConflictError("Only prisoners currently in custody can be assigned to a cell.")

        cell = lock_cell(cur, data["cell_id"])  # FOR UPDATE
        if cell["cell_status"] != "Available":
            raise ConflictError("That cell is not available (maintenance).")

        cur.execute("""SELECT 1 FROM cell_assignment
                       WHERE prisoner_id = %s AND cell_id = %s
                         AND assign_status = 'Active' AND end_date IS NULL""",
                    (data["prisoner_id"], data["cell_id"]))
        if cur.fetchone():
            raise ConflictError("The prisoner is already in that cell.")
        if active_occupancy(cur, cell["cell_id"]) >= cell["max_capacity"]:
            raise ConflictError("That cell is full.")

        # end the previous active assignment, then start the new one
        cur.execute("""UPDATE cell_assignment
                       SET end_date = GREATEST(assign_date, CURRENT_DATE), assign_status = 'Ended'
                       WHERE prisoner_id = %s AND assign_status = 'Active' AND end_date IS NULL""",
                    (data["prisoner_id"],))
        cur.execute("""INSERT INTO cell_assignment (prisoner_id, cell_id, assign_date, assign_status)
                       VALUES (%s, %s, CURRENT_DATE, 'Active')""",
                    (data["prisoner_id"], data["cell_id"]))