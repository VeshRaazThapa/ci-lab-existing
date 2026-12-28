FROM python:3.13-slim
RUN pip install --no-cache-dir uv
WORKDIR /srv
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project
COPY trail_api trail_api
CMD ["uv", "run", "--no-sync", "uvicorn", "trail_api.main:app", "--host", "0.0.0.0", "--port", "8000"]
