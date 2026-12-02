FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONPATH=/app/src \
    POETRY_VIRTUALENVS_CREATE=false \
    POETRY_NO_INTERACTION=1

WORKDIR /app

RUN pip install --no-cache-dir "poetry==2.5.2"

# Dependências primeiro: esta camada só refaz quando pyproject/lock mudam.
COPY pyproject.toml poetry.lock ./
RUN poetry install --only main --no-root

COPY alembic.ini ./
COPY migrations ./migrations
COPY src ./src

# Usuário sem privilégios; /data guarda os bancos SQLite (montado como volume).
RUN useradd --create-home --uid 1000 app && mkdir /data && chown app:app /data
USER app

EXPOSE 8000

# Aplica as migrations e sobe a API.
CMD ["sh", "-c", "alembic upgrade head && uvicorn multi_agent_chat.app:app --host 0.0.0.0 --port 8000"]
