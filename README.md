# Academic Grading Platform

An academic grading application built with Python, Streamlit, and Oracle Database. It provides dedicated dashboards for students, teachers, and administrators to manage grades and explore academic performance.

## Features

| Role | Features |
| --- | --- |
| Student | View grades, track GPA, explore performance charts, and download grade reports |
| Teacher | View courses and student rosters, add or update grades, and review course analytics |
| Administrator | Manage students, teachers, and courses, and view platform-wide statistics and grade history |

## Technology stack

- **Python** — application logic
- **Streamlit** — interactive web interface
- **Oracle Database** — data storage and database logic
- **python-oracledb** — Oracle database connectivity
- **Pandas** — data processing
- **Plotly** — interactive charts
- **SQL and PL/SQL** — database objects and calculations

## Project structure

```text
grading-platform/
├── grading_platform_app.py  # Streamlit application
├── config.py              # Database connection settings
├── verify_database.py     # Database verification utility
├── requirements.txt       # Python dependencies
├── sql_files/             # Oracle database setup and sample data scripts
└── README.md
```

## Getting started

### Prerequisites

- Python 3.11
- Access to an Oracle Database instance with a pluggable database (the original project specifies Oracle 19c or newer)
- Oracle Instant Client if required by your connection configuration

### Install Python dependencies

From the project directory, create and activate a virtual environment in PowerShell.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

### Prepare the database

The `sql_files/` directory contains scripts for creating and populating the project database. The application needs an initialized Oracle database and matching connection settings in `config.py`. Database setup must be completed before login and dashboards can work.

### Run the application

```powershell
python -m streamlit run grading_platform_app.py
```

Open the local URL printed by Streamlit, usually `http://localhost:8501`.

## Notes

- The interface can start without a working database connection. Login and database-backed features require Oracle.
- Use sample academic data for demonstrations. Keep real student records and database credentials out of the public repository.
