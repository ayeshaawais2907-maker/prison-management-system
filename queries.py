"""SQL fragments and small helpers shared by several route modules.
Everything here is constant SQL; user input is always passed as %s parameters."""
from errors import ValidationError


def name(alias):
    """Full name built from Ali's first_name / last_name columns."""
    return f"concat_ws(' ', {alias}.first_name, {alias}.last_name)"

# Every cell with its live occupancy (active assignments only).
CELL_OCCUPANCY_SQL = """
SELECT c.cell_id, c.prison_id, pr.prison_name, c.cell_no, c.cell_type, c.cell_status,
       c.max_capacity,
       COUNT(ca.prisoner_id)::int AS current_occupancy,
       (c.max_capacity - COUNT(ca.prisoner_id))::int AS spaces_left
FROM cell c
JOIN prison pr ON pr.prison_id = c.prison_id
LEFT JOIN cell_assignment ca
       ON ca.cell_id = c.cell_id AND ca.assign_status = 'Active' AND ca.end_date IS NULL
GROUP BY c.cell_id, pr.prison_id
"""

# Cells a prisoner can still be put into.
AVAILABLE_CELLS_SQL = (
    "SELECT cell_id, prison_id, prison_name, cell_no, cell_type, spaces_left FROM ("
    + CELL_OCCUPANCY_SQL
    + ") t WHERE cell_status = 'Available' AND spaces_left > 0 ORDER BY prison_name, cell_no"
)

IN_CUSTODY_PRISONERS_SQL = f"""
SELECT p.prisoner_id, {name('p')} AS full_name, p.cnic FROM prisoner p
WHERE EXISTS (SELECT 1 FROM prisoner_admission a
              WHERE a.prisoner_id = p.prisoner_id AND a.release_date IS NULL)
ORDER BY full_name
"""

NOT_IN_CUSTODY_PRISONERS_SQL = f"""
SELECT p.prisoner_id, {name('p')} AS full_name, p.cnic FROM prisoner p
WHERE NOT EXISTS (SELECT 1 FROM prisoner_admission a
                  WHERE a.prisoner_id = p.prisoner_id AND a.release_date IS NULL)
ORDER BY full_name
"""

# Join a staff table aliased "s" to its current department ("d").
CURRENT_DEPT_JOIN = """
LEFT JOIN LATERAL (
    SELECT sa.department_id FROM staff_assignment sa
    WHERE sa.staff_id = s.staff_id AND sa.assign_status = 'Active' AND sa.end_date IS NULL
    ORDER BY sa.start_date DESC LIMIT 1
) cur_sa ON TRUE
LEFT JOIN department d ON d.department_id = cur_sa.department_id
"""


def lock_prisoner(cur, prisoner_id):
    """Lock the prisoner row so two requests cannot change one prisoner at once."""
    cur.execute("SELECT prisoner_id FROM prisoner WHERE prisoner_id = %s FOR UPDATE",
                (prisoner_id,))
    row = cur.fetchone()
    if row is None:
        raise ValidationError("The selected prisoner does not exist.")
    return row


def has_open_admission(cur, prisoner_id):
    """The custody check: an admission with no release_date."""
    cur.execute("SELECT 1 FROM prisoner_admission WHERE prisoner_id = %s AND release_date IS NULL",
                (prisoner_id,))
    return cur.fetchone() is not None


def lock_cell(cur, cell_id):
    """Lock the cell row so two people cannot take the last space together."""
    cur.execute("SELECT cell_id, prison_id, cell_no, max_capacity, cell_status "
                "FROM cell WHERE cell_id = %s FOR UPDATE", (cell_id,))
    row = cur.fetchone()
    if row is None:
        raise ValidationError("The selected cell does not exist.")
    return row


def active_occupancy(cur, cell_id):
    cur.execute("SELECT COUNT(*) AS n FROM cell_assignment "
                "WHERE cell_id = %s AND assign_status = 'Active' AND end_date IS NULL", (cell_id,))
    return cur.fetchone()["n"]