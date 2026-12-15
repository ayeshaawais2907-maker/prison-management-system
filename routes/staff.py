"""Staff, departments and staff assignment."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all
from errors import AppError, ConflictError, ValidationError
from queries import CURRENT_DEPT_JOIN, name
from schemas import validate_staff, validate_staff_assignment
from .base import Routes, form_error

routes = Routes()

STAFF_SQL = (
    f"""SELECT s.staff_id, {name('s')} AS full_name, s.designation, d.dept_name AS department_name,
              pr.prison_name, s.cnic, s.contact_no, s.joining_date, s.salary
       FROM staff s
       LEFT JOIN prison pr ON pr.prison_id = s.prison_id"""
    + CURRENT_DEPT_JOIN
    + " ORDER BY full_name"
)

DEPARTMENTS_SQL = """
SELECT d.department_id, d.dept_name, d.description, COUNT(sa.staff_id)::int AS staff_count
FROM department d
LEFT JOIN staff_assignment sa
       ON sa.department_id = d.department_id AND sa.assign_status = 'Active' AND sa.end_date IS NULL
GROUP BY d.department_id
ORDER BY d.dept_name
"""

ASSIGNMENTS_SQL = f"""
SELECT {name('s')} AS full_name, d.dept_name, sa.start_date, sa.end_date, sa.assign_status
FROM staff_assignment sa
JOIN staff s ON s.staff_id = sa.staff_id
JOIN department d ON d.department_id = sa.department_id
ORDER BY sa.start_date DESC, sa.assign_status LIMIT 50
"""


def _prisons():
    return fetch_all("SELECT prison_id, prison_name FROM prison ORDER BY prison_name")


def _assign_context():
    return dict(
        staff=fetch_all(f"SELECT s.staff_id, {name('s')} AS full_name, s.designation "
                        "FROM staff s ORDER BY full_name"),
        departments=fetch_all("SELECT department_id, dept_name FROM department ORDER BY dept_name"),
        assignments=fetch_all(ASSIGNMENTS_SQL),
    )


@routes.route("/staff")
def staff():
    return render_template("staff.html", staff=fetch_all(STAFF_SQL))


@routes.route("/staff/add", methods=("GET", "POST"))
def add_staff():
    if request.method == "POST":
        try:
            data = validate_staff(request.form)
            with db_cursor(commit=True,
                           unique_msg="A staff member with this CNIC already exists.",
                           fk_msg="The selected prison does not exist.") as cur:
                cur.execute(
                    """INSERT INTO staff (prison_id, first_name, last_name, designation, cnic, gender,
                                          contact_no, joining_date, salary)
                       VALUES (%(prison_id)s, %(first_name)s, %(last_name)s, %(designation)s, %(cnic)s, %(gender)s,
                               %(contact_no)s, %(joining_date)s, %(salary)s)""", data)
        except AppError as exc:
            return form_error("staff_form.html", exc, prisons=_prisons())
        flash("Staff member added.", "success")
        return redirect(url_for("staff"))
    return render_template("staff_form.html", form={}, prisons=_prisons())


@routes.route("/departments")
def departments():
    return render_template("departments.html", departments=fetch_all(DEPARTMENTS_SQL))


@routes.route("/staff/assign", methods=("GET", "POST"))
def assign_staff():
    if request.method == "POST":
        try:
            _assign(validate_staff_assignment(request.form))
        except AppError as exc:
            return form_error("staff_assignment_form.html", exc, **_assign_context())
        flash("Staff member assigned.", "success")
        return redirect(url_for("departments"))
    return render_template("staff_assignment_form.html", form={}, **_assign_context())


def _assign(data):
    with db_cursor(commit=True,
                   fk_msg="The selected staff member or department does not exist.") as cur:
        cur.execute("SELECT staff_id FROM staff WHERE staff_id = %s FOR UPDATE", (data["staff_id"],))
        if cur.fetchone() is None:
            raise ValidationError("The selected staff member does not exist.")

        cur.execute("""SELECT department_id, start_date FROM staff_assignment
                       WHERE staff_id = %s AND assign_status = 'Active' AND end_date IS NULL
                       ORDER BY start_date DESC""", (data["staff_id"],))
        current = cur.fetchall()
        for row in current:
            if row["department_id"] == data["department_id"]:
                raise ConflictError("The staff member is already in that department.")
            if data["start_date"] < row["start_date"]:
                raise ValidationError("The new start date cannot be before the current assignment started.")

        # end the previous active assignment, then start the new one
        cur.execute("""UPDATE staff_assignment SET end_date = %s, assign_status = 'Ended'
                       WHERE staff_id = %s AND assign_status = 'Active' AND end_date IS NULL""",
                    (data["start_date"], data["staff_id"]))
        cur.execute("""INSERT INTO staff_assignment (staff_id, department_id, start_date, assign_status)
                       VALUES (%(staff_id)s, %(department_id)s, %(start_date)s, 'Active')""", data)