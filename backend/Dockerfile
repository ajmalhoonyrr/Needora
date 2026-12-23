FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
# SEED_DEMO=1 loads the catalogue and demo accounts (safe to run again, it skips existing rows)
CMD alembic upgrade head && if [ "$SEED_DEMO" = "1" ]; then python -m scripts.seed --demo; fi && uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000} --timeout-keep-alive 75
