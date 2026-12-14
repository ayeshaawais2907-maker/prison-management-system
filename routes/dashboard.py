"""Dashboard: GET /"""
from flask import render_template

from db import db_cursor
from queries import name
from .base import Routes

routes = Routes()

STATS_SQL = """
SELECT
  (SELECT COUNT(DISTINCT prisoner_id) FROM prisoner_admission WHERE release_date IS NULL) AS in_custody,
  (SELECT COUNT(*) FROM prisoner) AS total_prisoners,
  (SELECT COUNT(*) FROM cell) AS cells_total,
  (SELECT COUNT(*) FROM cell c
    WHERE c.cell_status = 'Available'
      AND (SELECT COUNT(*) FROM cell_assignment ca
           WHERE ca.cell_id = c.cell_id AND ca.assign_status = 'Active' AND ca.end_date IS NULL)
          < c.max_capacity) AS cells_free,
  (SELECT COUNT(*) FROM court_hearing
    WHERE hearing_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 7) AS hearings_week,
  (SELECT COUNT(DISTINCT cc.prisoner_id) FROM sentence s
    JOIN criminal_case cc ON cc.case_id = s.case_id
    WHERE s.end_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 30) AS releases_30d
"""

UPCOMING_HEARINGS_SQL = f"""
SELECT h.hearing_date, cc.case_no, {name('p')} AS full_name, co.court_name
FROM court_hearing h
JOIN criminal_case cc ON cc.case_id = h.case_id
JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
LEFT JOIN court co ON co.court_id = h.court_id
WHERE h.hearing_date >= CURRENT_DATE
ORDER BY h.hearing_date LIMIT 5
"""

RECENT_ADMISSIONS_SQL = f"""
SELECT a.admission_date, {name('p')} AS full_name, pr.prison_name, a.admission_status
FROM prisoner_admission a
JOIN prisoner p ON p.prisoner_id = a.prisoner_id
JOIN prison pr ON pr.prison_id = a.prison_id
ORDER BY a.admission_date DESC, a.admission_id DESC LIMIT 5
"""

DUE_RELEASES_SQL = f"""
SELECT {name('p')} AS full_name, cc.case_no, s.end_date
FROM sentence s
JOIN criminal_case cc ON cc.case_id = s.case_id
JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
WHERE s.end_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 30
ORDER BY s.end_date LIMIT 5
"""


@routes.route("/")
def dashboard():
    with db_cursor() as cur:
        cur.execute(STATS_SQL)
        stats = cur.fetchone()
        cur.execute(UPCOMING_HEARINGS_SQL)
        upcoming_hearings = cur.fetchall()
        cur.execute(RECENT_ADMISSIONS_SQL)
        recent_admissions = cur.fetchall()
        cur.execute(DUE_RELEASES_SQL)
        due_releases = cur.fetchall()
    return render_template("dashboard.html", stats=stats,
                           upcoming_hearings=upcoming_hearings,
                           recent_admissions=recent_admissions,
                           due_releases=due_releases)