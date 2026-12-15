"""Cases and court: cases, hearings, sentences, courts, crimes."""
from flask import flash, redirect, render_template, request, url_for
from psycopg2.extras import execute_values

from db import db_cursor, fetch_all, fetch_one, fetch_or_404
from queries import name
from errors import AppError, ConflictError, NotFoundError, ValidationError
from schemas import validate_case, validate_hearing, validate_sentence
from .base import Routes, form_error

routes = Routes()

LIST_SQL = f"""
SELECT cc.case_id, cc.case_no, cc.prisoner_id, {name('p')} AS full_name, co.court_name,
       string_agg(cr.crime_name, ', ' ORDER BY cr.crime_name) AS crimes,
       cc.filing_date, cc.case_status
FROM criminal_case cc
JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
LEFT JOIN court co ON co.court_id = cc.court_id
LEFT JOIN case_crime x ON x.case_id = cc.case_id
LEFT JOIN crime cr ON cr.crime_id = x.crime_id
GROUP BY cc.case_id, p.prisoner_id, co.court_id
ORDER BY cc.filing_date DESC, cc.case_id DESC
"""

CASE_SQL = f"""
SELECT cc.case_id, cc.case_no, cc.prisoner_id, {name('p')} AS full_name, co.court_name,
       cc.filing_date, cc.case_status, cc.case_description
FROM criminal_case cc
JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
LEFT JOIN court co ON co.court_id = cc.court_id
WHERE cc.case_id = %s
"""

CASE_SHORT_SQL = f"""
SELECT cc.case_id, cc.case_no, cc.filing_date, {name('p')} AS full_name
FROM criminal_case cc JOIN prisoner p ON p.prisoner_id = cc.prisoner_id
WHERE cc.case_id = %s
"""

COURTS_SQL = "SELECT court_id, court_name, loc AS location, contact_no FROM court ORDER BY court_name"
CRIMES_SQL = """SELECT crime_id, crime_name, crime_category, description, legal_reference
                FROM crime ORDER BY crime_category, crime_name"""


def _case_form_context():
    return dict(
        prisoners=fetch_all(f"SELECT p.prisoner_id, {name('p')} AS full_name, p.cnic "
                            "FROM prisoner p ORDER BY full_name"),
        courts=fetch_all("SELECT court_id, court_name, loc AS location FROM court ORDER BY court_name"),
        crimes=fetch_all("""SELECT crime_id, crime_name, crime_category, legal_reference
                            FROM crime ORDER BY crime_category, crime_name"""),
    )


def _courts():
    return fetch_all("SELECT court_id, court_name, loc AS location FROM court ORDER BY court_name")


@routes.route("/cases")
def cases():
    return render_template("cases.html", cases=fetch_all(LIST_SQL))


@routes.route("/cases/add", methods=("GET", "POST"))
def add_case():
    if request.method == "POST":
        try:
            data = validate_case(request.form)
            # the case and one case_crime row per crime: ONE transaction
            with db_cursor(commit=True,
                           unique_msg="A case with this case number already exists.",
                           fk_msg="The selected prisoner, court or crime does not exist.") as cur:
                cur.execute(
                    """INSERT INTO criminal_case (prisoner_id, court_id, case_no, filing_date,
                                                  case_status, case_description)
                       VALUES (%(prisoner_id)s, %(court_id)s, %(case_no)s, %(filing_date)s,
                               %(case_status)s, %(case_description)s)
                       RETURNING case_id""", data)
                case_id = cur.fetchone()["case_id"]
                execute_values(cur, "INSERT INTO case_crime (case_id, crime_id) VALUES %s",
                               [(case_id, crime_id) for crime_id in data["crime_ids"]])
        except AppError as exc:
            return form_error("case_form.html", exc, **_case_form_context())
        flash("Case registered.", "success")
        return redirect(url_for("case_detail", case_id=case_id))
    return render_template("case_form.html", form={}, **_case_form_context())


@routes.route("/cases/<int:case_id>")
def case_detail(case_id):
    case = fetch_or_404(CASE_SQL, (case_id,), "Case")
    with db_cursor() as cur:
        cur.execute("""SELECT cr.crime_name, cr.crime_category, cr.legal_reference
                       FROM case_crime x JOIN crime cr ON cr.crime_id = x.crime_id
                       WHERE x.case_id = %s ORDER BY cr.crime_name""", (case_id,))
        crimes = cur.fetchall()
        cur.execute("""SELECT h.hearing_date, co.court_name, h.judge_name, h.hearing_result,
                              h.next_hearing_date
                       FROM court_hearing h LEFT JOIN court co ON co.court_id = h.court_id
                       WHERE h.case_id = %s ORDER BY h.hearing_date DESC""", (case_id,))
        hearings = cur.fetchall()
        cur.execute("""SELECT sentence_type, duration_months, start_date, end_date
                       FROM sentence WHERE case_id = %s""", (case_id,))
        sentence = cur.fetchone()  # None when there is no sentence yet
    return render_template("case_detail.html", case=case, crimes=crimes,
                           hearings=hearings, sentence=sentence)


@routes.route("/cases/<int:case_id>/hearing", methods=("GET", "POST"))
def add_hearing(case_id):
    case = fetch_or_404(CASE_SHORT_SQL, (case_id,), "Case")
    if request.method == "POST":
        try:
            data = validate_hearing(request.form)
            if case["filing_date"] and data["hearing_date"] < case["filing_date"]:
                raise ValidationError("The hearing date cannot be before the case filing date.")
            data["case_id"] = case_id
            with db_cursor(commit=True, fk_msg="The selected court does not exist.") as cur:
                cur.execute(
                    """INSERT INTO court_hearing (case_id, court_id, hearing_date, judge_name,
                                            hearing_result, next_hearing_date)
                       VALUES (%(case_id)s, %(court_id)s, %(hearing_date)s, %(judge_name)s,
                               %(hearing_result)s, %(next_hearing_date)s)""", data)
        except AppError as exc:
            return form_error("hearing_form.html", exc, case=case, courts=_courts())
        flash("Hearing added.", "success")
        return redirect(url_for("case_detail", case_id=case_id))
    return render_template("hearing_form.html", form={}, case=case, courts=_courts())


@routes.route("/cases/<int:case_id>/sentence", methods=("GET", "POST"))
def add_sentence(case_id):
    case = fetch_or_404(CASE_SHORT_SQL, (case_id,), "Case")
    if request.method == "POST":
        try:
            data = validate_sentence(request.form)
            if case["filing_date"] and data["start_date"] < case["filing_date"]:
                raise ValidationError("The sentence cannot start before the case filing date.")
            data["case_id"] = case_id
            _save_sentence(data)
        except AppError as exc:
            return form_error("sentence_form.html", exc, case=case)
        flash("Sentence recorded.", "success")
        return redirect(url_for("case_detail", case_id=case_id))

    if fetch_one("SELECT 1 FROM sentence WHERE case_id = %s", (case_id,)):
        flash("This case already has a sentence.", "error")
        return redirect(url_for("case_detail", case_id=case_id))
    return render_template("sentence_form.html", form={}, case=case)


def _save_sentence(data):
    with db_cursor(commit=True,
                   unique_msg="This case already has a sentence.") as cur:
        # lock the case row so two people cannot add a sentence at the same time
        cur.execute("SELECT case_id FROM criminal_case WHERE case_id = %s FOR UPDATE",
                    (data["case_id"],))
        if cur.fetchone() is None:
            raise NotFoundError("Case not found.")
        cur.execute("SELECT 1 FROM sentence WHERE case_id = %s", (data["case_id"],))
        if cur.fetchone():
            raise ConflictError("This case already has a sentence.")
        # no end date typed: start date + duration
        cur.execute(
            """INSERT INTO sentence (case_id, sentence_type, duration_months, start_date, end_date)
               VALUES (%(case_id)s, %(sentence_type)s, %(duration_months)s, %(start_date)s,
                       COALESCE(%(end_date)s::date,
                                (%(start_date)s::date + make_interval(months => %(duration_months)s))::date))""",
            data)


@routes.route("/courts")
def courts():
    return render_template("courts.html", courts=fetch_all(COURTS_SQL))


@routes.route("/crimes")
def crimes():
    return render_template("crimes.html", crimes=fetch_all(CRIMES_SQL))