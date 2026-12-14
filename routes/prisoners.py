"""Prisoners: list + search, add, detail."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all, fetch_or_404
from queries import name
from errors import AppError
from schemas import validate_prisoner
from .base import Routes, form_error

routes = Routes()

IN_CUSTODY_EXPR = """EXISTS (SELECT 1 FROM prisoner_admission a
                    WHERE a.prisoner_id = p.prisoner_id AND a.release_date IS NULL)"""

LIST_SQL = f"""
SELECT p.prisoner_id, {name('p')} AS full_name, p.father_name, p.cnic, p.gender,
       p.reg_date AS registration_date,
       {IN_CUSTODY_EXPR} AS in_custody
FROM prisoner p
WHERE %(q)s = '' OR {name('p')} ILIKE %(like)s OR p.cnic ILIKE %(like)s
ORDER BY full_name
"""  # f-string only inserts a constant; user input goes through %(..)s

PRISONER_SQL = f"""
SELECT p.prisoner_id, {name('p')} AS full_name, p.father_name, p.cnic, p.gender,
       p.dob AS date_of_birth, p.address, p.contact AS contact_no,
       p.reg_date AS registration_date, {IN_CUSTODY_EXPR} AS in_custody
FROM prisoner p WHERE p.prisoner_id = %s
"""

ADMISSIONS_SQL = f"""
SELECT a.admission_id, a.admission_date, pr.prison_name, a.admission_reason,
       {name('s')} AS received_by_name, a.admission_status, a.release_date, a.release_type
FROM prisoner_admission a
JOIN prison pr ON pr.prison_id = a.prison_id
LEFT JOIN staff s ON s.staff_id = a.received_by
WHERE a.prisoner_id = %s
ORDER BY a.admission_date DESC, a.admission_id DESC
"""

CELL_HISTORY_SQL = """
SELECT c.cell_no, pr.prison_name, ca.assign_date, ca.end_date, ca.assign_status
FROM cell_assignment ca
JOIN cell c ON c.cell_id = ca.cell_id
JOIN prison pr ON pr.prison_id = c.prison_id
WHERE ca.prisoner_id = %s
ORDER BY ca.assign_date DESC
"""

CASES_SQL = """
SELECT cc.case_id, cc.case_no, co.court_name, cc.filing_date, cc.case_status
FROM criminal_case cc
LEFT JOIN court co ON co.court_id = cc.court_id
WHERE cc.prisoner_id = %s
ORDER BY cc.filing_date DESC
"""

VISITS_SQL = f"""
SELECT v.visit_date, v.visit_time, {name('vi')} AS visitor_name, v.relation, v.visit_status
FROM visit v
JOIN visitor vi ON vi.visitor_id = v.visitor_id
WHERE v.prisoner_id = %s
ORDER BY v.visit_date DESC, v.visit_time DESC
"""

MEDICAL_SQL = f"""
SELECT mr.examination_date, {name('ms')} AS medical_staff_name, mr.medical_condition, mr.treatment
FROM medical_record mr
LEFT JOIN medical_staff ms ON ms.medical_staff_id = mr.medical_staff_id
WHERE mr.prisoner_id = %s
ORDER BY mr.examination_date DESC
"""

PROGRAMS_SQL = """
SELECT rp.program_name, pp.enrollment_date, pp.completion_date, pp.participation_status, pp.grade
FROM prisoner_program pp
JOIN rehabilitation_program rp ON rp.program_id = pp.program_id
WHERE pp.prisoner_id = %s
ORDER BY pp.enrollment_date DESC
"""


def _like(q):
    """Escape LIKE wildcards so a typed % or _ is searched literally."""
    escaped = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"


@routes.route("/prisoners")
def prisoners():
    q = request.args.get("q", "").strip()
    rows = fetch_all(LIST_SQL, {"q": q, "like": _like(q)})
    return render_template("prisoners.html", prisoners=rows, q=q)


@routes.route("/prisoners/add", methods=("GET", "POST"))
def add_prisoner():
    if request.method == "POST":
        try:
            data = validate_prisoner(request.form)
            with db_cursor(commit=True,
                           unique_msg="A prisoner with this CNIC is already registered.") as cur:
                cur.execute(
                    """INSERT INTO prisoner (first_name, last_name, father_name, cnic, gender, dob,
                                             contact, address, reg_date)
                       VALUES (%(first_name)s, %(last_name)s, %(father_name)s, %(cnic)s,
                               %(gender)s, %(dob)s, %(contact)s, %(address)s, CURRENT_DATE)
                       RETURNING prisoner_id""", data)
                new_id = cur.fetchone()["prisoner_id"]
        except AppError as exc:
            return form_error("prisoner_form.html", exc)
        flash("Prisoner registered.", "success")
        return redirect(url_for("prisoner_detail", prisoner_id=new_id))
    return render_template("prisoner_form.html", form={})


@routes.route("/prisoners/<int:prisoner_id>")
def prisoner_detail(prisoner_id):
    prisoner = fetch_or_404(PRISONER_SQL, (prisoner_id,), "Prisoner")
    with db_cursor() as cur:
        def rows(sql):
            cur.execute(sql, (prisoner_id,))
            return cur.fetchall()

        context = dict(
            admissions=rows(ADMISSIONS_SQL),
            cell_history=rows(CELL_HISTORY_SQL),
            cases=rows(CASES_SQL),
            visits=rows(VISITS_SQL),
            medical=rows(MEDICAL_SQL),
            program_history=rows(PROGRAMS_SQL),
        )
    return render_template("prisoner_detail.html", prisoner=prisoner, **context)