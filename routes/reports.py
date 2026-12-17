"""Reports: 12 queries, optionally limited to one prisoner (?prisoner_id=X).

Every query receives the named parameter %(pid)s (NULL = no filter), so one
SQL text serves both "all prisoners" and "selected prisoner".
Reports 9 and 12 have different SQL/titles when a prisoner is selected."""
from flask import render_template, request

from db import db_cursor
from errors import NotFoundError
from queries import CURRENT_DEPT_JOIN, name
from .base import Routes

routes = Routes()

PID = "%(pid)s::int"  # constant text; the value is always passed as a parameter

# (title, sql, selected_title, selected_sql) - last two only when they differ.
REPORTS = [
    ("All registered prisoners",
     f"""SELECT p.prisoner_id, {name('p')} AS full_name, p.father_name, p.cnic, p.gender,
                p.dob AS date_of_birth, p.reg_date AS registration_date
         FROM prisoner p
         WHERE {PID} IS NULL OR p.prisoner_id = {PID}
         ORDER BY full_name""", None, None),

    ("Prisoners currently in custody",
     f"""SELECT p.prisoner_id, {name('p')} AS full_name, p.cnic, pr.prison_name, a.admission_date,
                a.admission_reason
         FROM prisoner_admission a
         JOIN prisoner p ON p.prisoner_id = a.prisoner_id
         JOIN prison pr ON pr.prison_id = a.prison_id
         WHERE a.release_date IS NULL AND ({PID} IS NULL OR a.prisoner_id = {PID})
         ORDER BY full_name""", None, None),

    ("Admission history",
     f"""SELECT {name('p')} AS full_name, pr.prison_name, a.admission_date, a.admission_reason,
                a.admission_status, a.release_date, a.release_type
         FROM prisoner_admission a
         JOIN prisoner p ON p.prisoner_id = a.prisoner_id
         JOIN prison pr ON pr.prison_id = a.prison_id
         WHERE {PID} IS NULL OR a.prisoner_id = {PID}
         ORDER BY a.admission_date DESC""", None, None),

    ("Cell occupancy",
     f"""SELECT pr.prison_name, c.cell_no, c.cell_type, c.cell_status, c.max_capacity,
                COUNT(ca.prisoner_id)::int AS current_occupancy,
                (c.max_capacity - COUNT(ca.prisoner_id))::int AS spaces_left
         FROM cell c
         JOIN prison pr ON pr.prison_id = c.prison_id
         LEFT JOIN cell_assignment ca
                ON ca.cell_id = c.cell_id AND ca.assign_status = 'Active' AND ca.end_date IS NULL
         WHERE {PID} IS NULL
            OR c.cell_id IN (SELECT cell_id FROM cell_assignment
                             WHERE prisoner_id = {PID}
                               AND assign_status = 'Active' AND end_date IS NULL)
         GROUP BY c.cell_id, pr.prison_id
         ORDER BY pr.prison_name, c.cell_no""", None, None),

    ("Cases by crime category",
     f"""SELECT cr.crime_category, COUNT(DISTINCT cc.case_id)::int AS total_cases
         FROM criminal_case cc
         JOIN case_crime x ON x.case_id = cc.case_id
         JOIN crime cr ON cr.crime_id = x.crime_id
         WHERE {PID} IS NULL OR cc.prisoner_id = {PID}
         GROUP BY cr.crime_category
         ORDER BY total_cases DESC, cr.crime_category""", None, None),

    ("Upcoming hearings",
     f"""SELECT h.hearing_date, cc.case_no, {name('p')} AS full_name, co.court_name, h.judge_name
         FROM court_hearing h
         JOIN criminal_case cc ON cc.case_id = h.case_id
         JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
         LEFT JOIN court co ON co.court_id = h.court_id
         WHERE h.hearing_date >= CURRENT_DATE AND ({PID} IS NULL OR cc.prisoner_id = {PID})
         ORDER BY h.hearing_date""", None, None),

    ("Sentences ending in 30 days",
     f"""SELECT {name('p')} AS full_name, cc.case_no, s.sentence_type, s.start_date, s.end_date,
                (s.end_date - CURRENT_DATE) AS days_left
         FROM sentence s
         JOIN criminal_case cc ON cc.case_id = s.case_id
         JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
         WHERE s.end_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 30
           AND ({PID} IS NULL OR cc.prisoner_id = {PID})
         ORDER BY s.end_date""", None, None),

    ("Visit history",
     f"""SELECT v.visit_date, v.visit_time, {name('p')} AS prisoner_name,
                {name('vi')} AS visitor_name, v.relation, v.visit_status
         FROM visit v
         JOIN prisoner p ON p.prisoner_id = v.prisoner_id
         JOIN visitor vi ON vi.visitor_id = v.visitor_id
         WHERE {PID} IS NULL OR v.prisoner_id = {PID}
         ORDER BY v.visit_date DESC, v.visit_time DESC""", None, None),

    ("Staff and departments",
     f"""SELECT {name('s')} AS full_name, s.designation, d.dept_name, pr.prison_name
        FROM staff s
        LEFT JOIN prison pr ON pr.prison_id = s.prison_id"""
     + CURRENT_DEPT_JOIN + " ORDER BY full_name",
     "Staff who dealt with the selected prisoner",
     f"""SELECT {name('s')} AS full_name, s.designation, d.dept_name, x.involvement
        FROM (SELECT a.received_by AS staff_id, 'Received at admission' AS involvement
              FROM prisoner_admission a WHERE a.prisoner_id = %(pid)s::int
              UNION
              SELECT v.staff_id, 'Supervised a visit'
              FROM visit v WHERE v.prisoner_id = %(pid)s::int) x
        JOIN staff s ON s.staff_id = x.staff_id"""
     + CURRENT_DEPT_JOIN + " ORDER BY full_name, x.involvement"),

    ("Medical records",
     f"""SELECT {name('p')} AS prisoner_name, mr.examination_date,
                {name('ms')} AS medical_staff_name, mr.medical_condition, mr.treatment
         FROM medical_record mr
         JOIN prisoner p ON p.prisoner_id = mr.prisoner_id
         LEFT JOIN medical_staff ms ON ms.medical_staff_id = mr.medical_staff_id
         WHERE {PID} IS NULL OR mr.prisoner_id = {PID}
         ORDER BY mr.examination_date DESC""", None, None),

    ("Prisoners enrolled in programs",
     f"""SELECT {name('p')} AS full_name, rp.program_name, rp.program_type, pp.enrollment_date,
                pp.completion_date, pp.participation_status, pp.grade
         FROM prisoner_program pp
         JOIN prisoner p ON p.prisoner_id = pp.prisoner_id
         JOIN rehabilitation_program rp ON rp.program_id = pp.program_id
         WHERE {PID} IS NULL OR pp.prisoner_id = {PID}
         ORDER BY rp.program_name, full_name""", None, None),

    ("Participants per program",
     f"""SELECT rp.program_name, rp.program_type, rp.program_status,
                COUNT(pp.prisoner_id)::int AS participants
         FROM rehabilitation_program rp
         LEFT JOIN prisoner_program pp ON pp.program_id = rp.program_id
         WHERE {PID} IS NULL
            OR rp.program_id IN (SELECT program_id FROM prisoner_program WHERE prisoner_id = {PID})
         GROUP BY rp.program_id
         ORDER BY rp.program_name""",
     "Participants per program (programs the selected prisoner is enrolled in)", None),
]


@routes.route("/reports")
def reports():
    pid = request.args.get("prisoner_id", type=int)
    with db_cursor() as cur:
        selected = None
        if pid is not None:
            cur.execute(f"SELECT p.prisoner_id, {name('p')} AS full_name, p.cnic "
                        "FROM prisoner p WHERE p.prisoner_id = %s", (pid,))
            selected = cur.fetchone()
            if selected is None:
                raise NotFoundError("Prisoner not found.")

        cur.execute(f"SELECT p.prisoner_id, {name('p')} AS full_name FROM prisoner p ORDER BY full_name")
        prisoners = cur.fetchall()

        results = []
        for title, sql, selected_title, selected_sql in REPORTS:
            if selected:
                title = selected_title or f"{title} (selected prisoner)"
                sql = selected_sql or sql
            cur.execute(sql, {"pid": pid})
            results.append({"title": title,
                            "columns": [d.name for d in cur.description],
                            "rows": cur.fetchall()})
    return render_template("reports.html", reports=results, prisoners=prisoners,
                           selected_prisoner=selected)