"""Server-side validation. Each validate_* function takes request.form and
returns a clean dict ready to be used as named SQL parameters, or raises
ValidationError with a message that is shown to the user."""
import re
from datetime import date, datetime
from decimal import Decimal, InvalidOperation

from errors import ValidationError

# ---- Allowed values (keep identical to the database and to the page colours)
CASE_STATUSES = ("Ongoing", "Closed", "Appealed")
CELL_STATUSES = ("Available", "Maintenance")
VISIT_STATUSES = ("Scheduled", "Completed", "Cancelled")
PROGRAM_STATUSES = ("Scheduled", "Ongoing", "Completed", "Cancelled")
RELEASE_TYPES = ("Sentence completed", "Bail", "Parole", "Acquitted", "Transfer", "Other")
GENDERS = ("MALE", "FEMALE", "OTHER")  # Ali's CHECK uses capital letters

CNIC_RE = re.compile(r"^(\d{5})-?(\d{7})-?(\d)$")
PHONE_RE = re.compile(r"^[0-9+\-\s()]{7,20}$")


# ---- Field helpers ---------------------------------------------------------
def _label(key, label):
    return label or key.replace("_", " ")


def text(form, key, label=None, required=False, max_len=255):
    label = _label(key, label)
    value = (form.get(key) or "").strip()
    if not value:
        if required:
            raise ValidationError(f"{label.capitalize()} is required.")
        return None
    if len(value) > max_len:
        raise ValidationError(f"{label.capitalize()} is too long (maximum {max_len} characters).")
    return value


def integer(form, key, label=None, required=True, minimum=None):
    label = _label(key, label)
    raw = text(form, key, label, required)
    if raw is None:
        return None
    try:
        value = int(raw)
    except ValueError:
        raise ValidationError(f"{label.capitalize()} must be a whole number.") from None
    if minimum is not None and value < minimum:
        raise ValidationError(f"{label.capitalize()} must be at least {minimum}.")
    return value


def money(form, key, label=None, required=True):
    label = _label(key, label)
    raw = text(form, key, label, required)
    if raw is None:
        return None
    try:
        value = Decimal(raw)
    except InvalidOperation:
        raise ValidationError(f"{label.capitalize()} must be a number.") from None
    if not value.is_finite() or value < 0:
        raise ValidationError(f"{label.capitalize()} cannot be negative.")
    return value


def parse_date(form, key, label=None, required=True, not_future=False):
    label = _label(key, label)
    raw = text(form, key, label, required)
    if raw is None:
        return None
    try:
        value = date.fromisoformat(raw)
    except ValueError:
        raise ValidationError(f"{label.capitalize()} must be a valid date.") from None
    if not_future and value > date.today():
        raise ValidationError(f"{label.capitalize()} cannot be in the future.")
    return value


def parse_time(form, key, label=None, required=True):
    label = _label(key, label)
    raw = text(form, key, label, required)
    if raw is None:
        return None
    for fmt in ("%H:%M", "%H:%M:%S"):
        try:
            return datetime.strptime(raw, fmt).time()
        except ValueError:
            continue
    raise ValidationError(f"{label.capitalize()} must be a valid time.")


def choice(form, key, allowed, label=None, required=True, default=None):
    label = _label(key, label)
    raw = text(form, key, label, required=False)
    if raw is None:
        if default is not None:
            return default
        if required:
            raise ValidationError(f"{label.capitalize()} is required.")
        return None
    if raw not in allowed:
        raise ValidationError(f"{label.capitalize()} must be one of: {', '.join(allowed)}.")
    return raw


def cnic(form, key="cnic"):
    """13 digits, stored as 12345-1234567-1 (change here if Ali stores it differently)."""
    raw = text(form, key, "CNIC", required=True, max_len=20)
    match = CNIC_RE.match(raw)
    if not match:
        raise ValidationError("CNIC must have 13 digits (format 12345-1234567-1).")
    return "-".join(match.groups())


def phone(form, key="contact_no"):
    raw = text(form, key, "contact number", required=False, max_len=20)
    if raw is not None and not PHONE_RE.match(raw):
        raise ValidationError("Contact number is not valid.")
    return raw


def id_list(form, key, label):
    raw = form.getlist(key) if hasattr(form, "getlist") else list(form.get(key, []))
    ids = []
    for item in raw:
        try:
            ids.append(int(item))
        except (TypeError, ValueError):
            raise ValidationError(f"{label.capitalize()} contains an invalid selection.") from None
    ids = list(dict.fromkeys(ids))  # remove duplicates, keep order
    if not ids:
        raise ValidationError(f"Select at least one {label}.")
    return ids


def ensure_order(start, end, message, allow_equal=False):
    if start is not None and end is not None:
        if end < start or (end == start and not allow_equal):
            raise ValidationError(message)


def person_name(form, key="full_name", label="full name"):
    """Ali's tables store first_name and last_name: split the typed name at the last space."""
    raw = text(form, key, label, required=True, max_len=100)
    first, _, last = raw.rpartition(" ")
    if not first:
        return raw, None
    return first.strip(), last.strip()


def gender(form, key="gender"):
    raw = text(form, key, "gender", required=True, max_len=20)
    value = raw.upper()
    if value not in GENDERS:
        raise ValidationError("Gender must be one of: Male, Female, Other.")
    return value


# ---- Entity validators -----------------------------------------------------
def validate_prisoner(form):
    first, last = person_name(form)
    return {
        "first_name": first,
        "last_name": last,
        "father_name": text(form, "father_name", max_len=100),
        "cnic": cnic(form),
        "gender": gender(form),
        "dob": parse_date(form, "date_of_birth", "date of birth", True, not_future=True),
        "contact": phone(form),
        "address": text(form, "address", max_len=500),
    }


def validate_visitor(form):
    first, last = person_name(form)
    return {
        "first_name": first,
        "last_name": last,
        "cnic": cnic(form),
        "contact_no": phone(form),
        "address": text(form, "address", max_len=500),
    }


def validate_staff(form):
    first, last = person_name(form)
    return {
        "prison_id": integer(form, "prison_id", "prison", minimum=1),
        "first_name": first,
        "last_name": last,
        "designation": text(form, "designation", required=True, max_len=100),
        "cnic": cnic(form),
        "gender": gender(form),
        "contact_no": phone(form),
        "joining_date": parse_date(form, "joining_date", "joining date", not_future=True),
        "salary": money(form, "salary"),
    }


def validate_cell(form):
    return {
        "prison_id": integer(form, "prison_id", "prison", minimum=1),
        "cell_no": integer(form, "cell_no", "cell number", minimum=1),
        "cell_type": text(form, "cell_type", "cell type", required=True, max_len=50),
        "max_capacity": integer(form, "max_capacity", "maximum capacity", minimum=1),
        "cell_status": choice(form, "cell_status", CELL_STATUSES, "cell status", default="Available"),
    }


def validate_admission(form):
    return {
        "prisoner_id": integer(form, "prisoner_id", "prisoner", minimum=1),
        "prison_id": integer(form, "prison_id", "prison", minimum=1),
        "cell_id": integer(form, "cell_id", "cell", minimum=1),
        "received_by": integer(form, "received_by", "receiving staff member", minimum=1),
        "admission_date": parse_date(form, "admission_date", "admission date", not_future=True),
        "admission_reason": text(form, "admission_reason", "admission reason", required=True, max_len=500),
    }


def validate_release(form):
    return {
        "release_date": parse_date(form, "release_date", "release date", not_future=True),
        "release_type": choice(form, "release_type", RELEASE_TYPES, "release type"),
    }


def validate_cell_assignment(form):
    return {
        "prisoner_id": integer(form, "prisoner_id", "prisoner", minimum=1),
        "cell_id": integer(form, "cell_id", "cell", minimum=1),
    }


def validate_case(form):
    return {
        "prisoner_id": integer(form, "prisoner_id", "prisoner", minimum=1),
        "court_id": integer(form, "court_id", "court", minimum=1),
        "case_no": text(form, "case_no", "case number", required=True, max_len=50),
        "filing_date": parse_date(form, "filing_date", "filing date", not_future=True),
        "case_status": choice(form, "case_status", CASE_STATUSES, "case status", default="Ongoing"),
        "case_description": text(form, "case_description", "case description", max_len=2000),
        "crime_ids": id_list(form, "crime_ids", "crime"),
    }


def validate_hearing(form):
    data = {
        "court_id": integer(form, "court_id", "court", minimum=1),
        "hearing_date": parse_date(form, "hearing_date", "hearing date"),
        "judge_name": text(form, "judge_name", "judge name", required=True, max_len=100),
        "next_hearing_date": parse_date(form, "next_hearing_date", "next hearing date", required=False),
        "hearing_result": text(form, "hearing_result", "hearing result", max_len=500),
    }
    ensure_order(data["hearing_date"], data["next_hearing_date"],
                 "The next hearing date must be after the hearing date.")
    return data


def validate_sentence(form):
    data = {
        "sentence_type": text(form, "sentence_type", "sentence type", required=True, max_len=100),
        "duration_months": integer(form, "duration_months", "duration (months)", minimum=1),
        "start_date": parse_date(form, "start_date", "start date"),
        "end_date": parse_date(form, "end_date", "end date", required=False),
    }
    ensure_order(data["start_date"], data["end_date"], "The end date must be after the start date.")
    return data


def validate_visit(form):
    return {
        "prisoner_id": integer(form, "prisoner_id", "prisoner", minimum=1),
        "visitor_id": integer(form, "visitor_id", "visitor", minimum=1),
        "staff_id": integer(form, "staff_id", "supervising staff member", minimum=1),
        "visit_date": parse_date(form, "visit_date", "visit date"),
        "visit_time": parse_time(form, "visit_time", "visit time"),
        "relation": text(form, "relation", required=True, max_len=50),
        "visit_status": choice(form, "visit_status", VISIT_STATUSES, "visit status", default="Scheduled"),
    }


def validate_medical(form):
    return {
        "prisoner_id": integer(form, "prisoner_id", "prisoner", minimum=1),
        "medical_staff_id": integer(form, "medical_staff_id", "medical staff member", minimum=1),
        "examination_date": parse_date(form, "examination_date", "examination date", not_future=True),
        "medical_condition": text(form, "medical_condition", "medical condition", required=True, max_len=255),
        "treatment": text(form, "treatment", max_len=500),
        "medical_notes": text(form, "medical_notes", "medical notes", max_len=2000),
    }


def validate_program(form):
    data = {
        "program_name": text(form, "program_name", "program name", required=True, max_len=100),
        "program_type": text(form, "program_type", "program type", required=True, max_len=50),
        "program_status": choice(form, "program_status", PROGRAM_STATUSES, "program status", default="Scheduled"),
        "start_date": parse_date(form, "start_date", "start date"),
        "end_date": parse_date(form, "end_date", "end date", required=False),
        "description": text(form, "description", max_len=1000),
    }
    ensure_order(data["start_date"], data["end_date"],
                 "The end date cannot be before the start date.", allow_equal=True)
    return data


def validate_enrollment(form):
    return {
        "prisoner_id": integer(form, "prisoner_id", "prisoner", minimum=1),
        "program_id": integer(form, "program_id", "program", minimum=1),
        "enrollment_date": parse_date(form, "enrollment_date", "enrollment date", not_future=True),
    }


def validate_staff_assignment(form):
    return {
        "staff_id": integer(form, "staff_id", "staff member", minimum=1),
        "department_id": integer(form, "department_id", "department", minimum=1),
        "start_date": parse_date(form, "start_date", "start date"),
    }