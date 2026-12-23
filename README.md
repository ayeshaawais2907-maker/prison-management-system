# Prison Management System

A database-driven web application for prison administration. It manages prisoners, admissions and releases, cell placement, court cases, hearings and sentences, visitors and visits, staff, medical records, and rehabilitation programs.

Built as a Database Systems course project.

**All data used for demonstration is fictional.**

## Team

| Member | Role |
|---|---|
| Ali Muavia | Database design, ERD and SQL schema |
| Mahnoor | Backend, application logic and database connection |
| Ayesha Awais | Frontend pages, forms, interface and administrator authentication |
| Sartaj Alam | Testing and documentation |

## Technologies

- **Database:** PostgreSQL 18 (pgAdmin 4 for running SQL)
- **Backend:** Python 3, Flask, psycopg2
- **Frontend:** HTML, CSS, JavaScript, Jinja2 templates
- **Authentication:** Flask session-based administrator authentication
- **Tools:** Visual Studio Code, Git and GitHub

## Features

- Prisoner records and management
- Prison admissions and releases
- Prison and cell management
- Court cases, hearings and sentences
- Visitor registration and visit records
- Staff management
- Medical records
- Rehabilitation programs
- Dashboard and reports
- Administrator login and logout
- Protected application pages
- Secure password hashing
- Administrator account creation and password reset

## How to Run

### 1. Install the Required Tools

Install the following:

- [Python 3](https://www.python.org/downloads/) (tick "Add python.exe to PATH" during installation)
- [PostgreSQL](https://www.postgresql.org/download/windows/) (includes pgAdmin; remember the password you choose)
- [Git](https://git-scm.com/download/win)
- [Visual Studio Code](https://code.visualstudio.com/)

### 2. Get the Project

Clone the repository:

```bash
git clone https://github.com/ayeshaawais2907-maker/prison-management-system.git
```

Open the `prison-management-system` folder in VS Code using **File → Open Folder**.

Open a terminal using **Terminal → New Terminal**.

### 3. Set Up Python

Create and activate a virtual environment:

```powershell
python -m venv venv
venv\Scripts\activate
```

Install the required packages:

```powershell
pip install -r requirements.txt
```

You should see `(venv)` at the beginning of the terminal line.

### 4. Create and Set Up the Database

1. Open pgAdmin.
2. Right-click **Databases** and select **Create → Database**.
3. Name the database `prison_db`.
4. Right-click `prison_db` and open **Query Tool**.
5. Open and execute `schema_fixed.sql` from the project's main folder using F5. This creates the database tables and relationships.
6. Open and execute `seed_test_data.sql` to insert fictional sample records.
7. Open and execute `admin_login.sql` to create the administrator account table.

Run these SQL scripts in the order shown above.

### 5. Configure Database Connection and Application Settings

Copy the example configuration file:

```powershell
copy config_example.py config.py
```

Open `config.py` and:

- Replace `YOUR_PASSWORD` with your PostgreSQL password.
- Set `SECRET_KEY` to a long, randomly generated secret value.

Keep `config.py` private. It must never be uploaded to GitHub.

### 6. Create an Administrator Account

Before starting the application, run:

```powershell
python create_admin.py
```

Follow the prompts to enter:

- Administrator username
- Administrator full name
- Administrator password

The username must contain 3–50 characters, and the password must contain at least 8 characters. You will be asked to enter the password twice for confirmation.

The password is stored as a secure hash rather than plain text.

**Forgot your administrator password?**

Run `python create_admin.py` again and enter the existing username with a new password. The script updates the existing account instead of creating a duplicate. It also resets the failed-login counter and account lockout.

### 7. Start the Application

Run:

```powershell
python app.py
```

Open the following address in your browser:

http://127.0.0.1:5000

Log in using the administrator credentials created in Step 6.

To stop the application, press `Ctrl + C` in the terminal.

## Administrator Authentication

The application includes administrator authentication to protect access to the system.

- Administrators must log in before accessing protected application pages.
- Administrators can log out using the logout option.
- Authentication uses Flask sessions.
- Passwords are stored as hashes in the database.
- Administrator accounts can be created or updated using `create_admin.py`.

## Project Structure

```text
prison-management-system/
│
├── app.py
├── auth.py
├── create_admin.py
├── db.py
├── config_example.py
├── admin_login.sql
├── schema_fixed.sql
├── seed_test_data.sql
├── requirements.txt
├── README.md
│
├── templates/
│   ├── login.html
│   ├── base.html
│   └── ...
│
└── static/
    └── style.css
```

The `templates/` folder contains the HTML/Jinja2 pages, while `static/` contains frontend assets such as CSS and JavaScript.

## Working on the Project

Each team member works on their assigned Git branch and shares changes through pull requests into `main`.

| Team Member | Branch |
|---|---|
| Ali Muavia | `member1-db` |
| Mahnoor | `member2-backend` |
| Ayesha Awais | `member3-frontend` |
| Sartaj Alam | `member4-testing` |

The team follows a shared GitHub workflow for committing, pushing and merging changes.

### Important: Files That Must Not Be Uploaded

Never upload:

- `config.py`
- `.env` files
- The `venv/` virtual environment folder
- Database passwords
- Private application secrets

These files and credentials must remain local.

---

**Database Systems Course Project**