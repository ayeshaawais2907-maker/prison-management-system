"""Create the administrator account, or reset a forgotten password.

Run in a terminal:  python create_admin.py
"""
from getpass import getpass

from werkzeug.security import generate_password_hash

from db import db_cursor


def main():
    username = input("Admin username: ").strip()
    full_name = input("Full name: ").strip() or None
    password = getpass("Password (at least 8 characters, hidden while typing): ")

    if not 3 <= len(username) <= 50:
        raise SystemExit("Username must be 3 to 50 characters.")
    if len(password) < 8:
        raise SystemExit("Password must be at least 8 characters.")
    if password != getpass("Type the password again: "):
        raise SystemExit("The passwords do not match.")

    with db_cursor(commit=True) as cur:
        cur.execute(
            """INSERT INTO admin_user (username, password_hash, full_name)
               VALUES (%s, %s, %s)
               ON CONFLICT ((lower(username))) DO UPDATE
               SET password_hash = EXCLUDED.password_hash,
                   full_name = COALESCE(EXCLUDED.full_name, admin_user.full_name),
                   failed_attempts = 0,
                   locked_until = NULL""",
            (username, generate_password_hash(password), full_name))
    print(f"Done. You can now log in as '{username}'.")


if __name__ == "__main__":
    main()
