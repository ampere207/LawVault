FROM python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy
COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /usr/local/bin/uv
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv uv sync --frozen --no-dev --no-install-project
COPY lawvault_ai ./lawvault_ai
RUN --mount=type=cache,target=/root/.cache/uv uv sync --frozen --no-dev
RUN useradd --system --uid 10001 ai && mkdir -p /var/lib/lawvault/dossier-pki && chown ai /var/lib/lawvault/dossier-pki
USER ai
EXPOSE 8000
CMD ["/app/.venv/bin/uvicorn", "lawvault_ai.main:app", "--host", "0.0.0.0", "--port", "8000"]
