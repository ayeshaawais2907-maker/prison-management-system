# Prison Management System

A database-driven web application for prison administration. It records prisoners, admissions and
releases, cell placement, court cases, hearings and sentences, visitors and visits, staff, medical
records and rehabilitation programs. Built for the Database Systems course project.

All data used for demonstration is fictional.

## Team

| Member | Role |
|---|---|
| Ali Muavia | Database design, ERD and SQL schema |
| Mahnoor | Backend, application logic and database connection |
| Ayesha Awais | Frontend pages, forms and interface |
| Sartaj Alam | Testing and documentation |

## Technologies

- **Database:** PostgreSQL 18 (pgAdmin 4 for running SQL)
- **Backend:** Python 3, Flask, psycopg2
- **Frontend:** HTML, CSS, JavaScript, Jinja2 templates
- **Tools:** Visual Studio Code, Git and GitHub

## How to run

### 1. Install the tools

- [Python 3](https://www.python.org/downloads/) (tick "Add python.exe to PATH" during install)
- [PostgreSQL](https://www.postgresql.org/download/windows/) (includes pgAdmin; remember the password you choose)
- [Git](https://git-scm.com/download/win)
- [Visual Studio Code](https://code.visualstudio.com/)

### 2. Get the project

```
git clone https://github.com/ayeshaawais2907-maker/prison-management-system.git
```

Open the new `prison-management-system` folder in VS Code (File, then Open Folder) and open a terminal
(Terminal, then New Terminal).

### 3. Set up Python

```
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

You should see `(venv)` at the start of the terminal line.

### 4. Create the database

1. Open pgAdmin, right-click **Databases**, choose **Create, then Database**, and name it `prison_db`.
2. Right-click `prison_db`, choose **Query Tool**, click the **Open File** (folder) icon, and run these
   files from the `database/` folder one at a time with **F5**, in this order:
   1. `reset.sql`
   2. `schema.sql`
   3. `sample_data.sql`
   4. `triggers.sql`, `views.sql` and `reports.sql` (when they are added)

### 5. Add your database password

Copy the example settings file and put your own PostgreSQL password in the copy:

```
copy config_example.py config.py
```

Open `config.py` and replace `YOUR_PASSWORD` with your password. This file is private and is never
uploaded to GitHub.

### 6. Start the application

```
python app.py
```

Open http://127.0.0.1:5000 in your browser. Press `Ctrl+C` in the terminal to stop it.

### Just want to see the pages?

The frontend can be viewed without a database. It uses made-up sample data:

```
python preview_app.py
```

Then open http://127.0.0.1:5000. Forms in this preview do not save anything.

## Project structure

```
prison-management-system/
  app.py, db.py, config_example.py     backend (Mahnoor)
  database/                            SQL scripts (Ali)
  templates/, static/                  pages and styling (Ayesha)
  preview_app.py, fake_data.py         frontend preview with sample data (Ayesha)
  PAGE_CONTRACT.md                     data each page expects from the backend
  docs/, tests/                        report, manual, test plan, bug log (Sartaj)
  requirements.txt                     Python packages
```

## Working on the project

Each member works on their own branch (`member1-db`, `member2-backend`, `member3-frontend`, `member4-testing`) and
shares work through pull requests into `main`. See the team GitHub guide for the daily routine.
Never upload `config.py`, the `venv` folder or any password.