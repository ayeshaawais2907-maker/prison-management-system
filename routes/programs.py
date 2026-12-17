"""Rehabilitation programs: list, add, enroll, participants."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all, fetch_or_404
from errors import AppError, ConflictError, ValidationError
from queries import IN_CUSTODY_PRISONERS_SQL, has_open_admission, lock_prisoner, name
from schemas import validate_enrollment, validate_program
from .base import Routes, form_error

routes = Routes()

PROGRAMS_SQL = """
SELECT rp.program_id, rp.program_name, rp.program_type, rp.description, rp.start_date,
       rp.end_date, COUNT(pp.prisoner_id)::int AS participants, rp.program_status
FROM rehabilitation_program rp
LEFT JOIN prisoner_program pp ON pp.program_id = rp.program_id
GROUP BY rp.program_id
ORDER BY rp.start_date DESC, rp.program_name
"""

PROGRAM_SQL = """
SELECT program_id, program_name, program_type, program_status, start_date, end_date
FROM rehabilitation_program WHERE program_id = %s
"""

PARTICIPANTS_SQL = f"""
SELECT p.prisoner_id, {name('p')} AS full_name, pp.enrollment_date, pp.completion_date,
       pp.participation_status, pp.grade
FROM prisoner_program pp
JOIN prisoner p ON p.prisoner_id = pp.prisoner_id
WHERE pp.program_id = %s
ORDER BY pp.enrollment_date, full_name
"""

OPEN_PROGRAMS_SQL = """
SELECT program_id, program_name, program_type FROM rehabilitation_program
WHERE program_status IN ('Scheduled', 'Ongoing') ORDER BY program_name
"""


def _enroll_context():
    return dict(prisoners=fetch_all(IN_CUSTODY_PRISONERS_SQL), programs=fetch_all(OPEN_PROGRAMS_SQL))


@routes.route("/programs")
def programs():
    return render_template("programs.html", programs=fetch_all(PROGRAMS_SQL))


@routes.route("/programs/add", methods=("GET", "POST"))
def add_program():
    if request.method == "POST":
        try:
            data = validate_program(request.form)
            with db_cursor(commit=True, unique_msg="A program with this name already exists.") as cur:
                cur.execute(
                    """INSERT INTO rehabilitation_program (program_name, program_type, program_status,
                                                           start_date, end_date, description)
                       VALUES (%(program_name)s, %(program_type)s, %(program_status)s,
                               %(start_date)s, %(end_date)s, %(description)s)""", data)
        except AppError as exc:
            return form_error("program_form.html", exc)
        flash("Program created.", "success")
        return redirect(url_for("programs"))
    return render_template("program_form.html", form={})


@routes.route("/programs/enroll", methods=("GET", "POST"))
def enroll_prisoner():
    if request.method == "POST":
        try:
            _enroll(validate_enrollment(request.form))
        except AppError as exc:
            return form_error("enroll_form.html", exc, **_enroll_context())
        flash("Prisoner enrolled.", "success")
        return redirect(url_for("programs"))
    return render_template("enroll_form.html", form={}, **_enroll_context())


def _enroll(data):
    with db_cursor(commit=True,
                   unique_msg="This prisoner is already enrolled in that program.") as cur:
        lock_prisoner(cur, data["prisoner_id"])
        if not has_open_admission(cur, data["prisoner_id"]):
            raise ConflictError("Only prisoners currently in custody can be enrolled.")

        cur.execute("SELECT program_status FROM rehabilitation_program WHERE program_id = %s",
                    (data["program_id"],))
        program = cur.fetchone()
        if program is None:
            raise ValidationError("The selected program does not exist.")
        if program["program_status"] in ("Completed", "Cancelled"):
            raise ConflictError("That program is no longer open for enrolment.")

        cur.execute("SELECT 1 FROM prisoner_program WHERE prisoner_id = %s AND program_id = %s",
                    (data["prisoner_id"], data["program_id"]))
        if cur.fetchone():
            raise ConflictError("This prisoner is already enrolled in that program.")

        cur.execute(
            """INSERT INTO prisoner_program (prisoner_id, program_id, enrollment_date,
                                             participation_status)
               VALUES (%(prisoner_id)s, %(program_id)s, %(enrollment_date)s, 'Enrolled')""", data)


@routes.route("/programs/<int:program_id>/participants")
def program_participants(program_id):
    program = fetch_or_404(PROGRAM_SQL, (program_id,), "Program")
    participants = fetch_all(PARTICIPANTS_SQL, (program_id,))
    return render_template("participants.html", program=program, participants=participants)