@echo off
cd /d %~dp0
if not exist .venv (
  python -m venv .venv
  .venv\Scripts\pip install -r requirements.txt
)
.venv\Scripts\alembic upgrade head
.venv\Scripts\python -m scripts.seed --demo
.venv\Scripts\uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
