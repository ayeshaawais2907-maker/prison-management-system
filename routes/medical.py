"""Medical records and medical staff."""
from flask import flash, redirect, render_template, request, url_for

from db import db_cursor, fetch_all
from queries import name
from errors import AppError
from schemas import validate_medical
from .base import Routes, form_error

routes = Routes()

RECORDS_SQL = f"""
SELECT mr.prisoner_id, {name('p')} AS prisoner_name, mr.examination_date,
       {name('ms')} AS medical_staff_name, mr.medical_condition, mr.treatment, mr.medical_notes
FROM medical_record mr
JOIN prisoner p ON p.prisoner_id = mr.prisoner_id
LEFT JOIN medical_staff ms ON ms.medical_staff_id = mr.medical_staff_id
ORDER BY mr.examination_date DESC
"""

MEDICAL_STAFF_SQL = f"""
SELECT ms.medical_staff_id, {name('ms')} AS full_name, ms.specialization, ms.qualification,
       pr.prison_name, ms.contact_no
FROM medical_staff ms
LEFT JOIN prison pr ON pr.prison_id = ms.prison_id
ORDER BY full_name
"""


def _form_context():
    return dict(
        prisoners=fetch_all(f"SELECT p.prisoner_id, {name('p')} AS full_name "
                            "FROM prisoner p ORDER BY full_name"),
        medical_staff=fetch_all(f"""SELECT ms.medical_staff_id, {name('ms')} AS full_name, ms.specialization
                                   FROM medical_staff ms ORDER BY full_name"""),
    )


@routes.route("/medical")
def medical_records():
    return render_template("medical_records.html", records=fetch_all(RECORDS_SQL))


@routes.route("/medical/add", methods=("GET", "POST"))
def add_medical_record():
    if request.method == "POST":
        try:
            data = validate_medical(request.form)
            with db_cursor(commit=True,
                           fk_msg="The selected prisoner or medical staff member does not exist.") as cur:
                cur.execute(
                    """INSERT INTO medical_record (prisoner_id, medical_staff_id, examination_date,
                                                   medical_condition, treatment, medical_notes)
                       VALUES (%(prisoner_id)s, %(medical_staff_id)s, %(examination_date)s,
                               %(medical_condition)s, %(treatment)s, %(medical_notes)s)""", data)
        except AppError as exc:
            return form_error("medical_form.html", exc, **_form_context())
        flash("Medical record saved.", "success")
        return redirect(url_for("medical_records"))
    return render_template("medical_form.html", form={}, **_form_context())


@routes.route("/medical/staff")
def medical_staff():
    return render_template("medical_staff.html", medical_staff=fetch_all(MEDICAL_STAFF_SQL))