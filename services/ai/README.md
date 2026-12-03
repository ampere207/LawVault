# lawvault-ai

Python 3.12 + FastAPI service, **internal only** (spec §6.2): no host ports, internal Docker network, and from P2.3
every request carries a signed scope token whose case IDs filter every query.

P1.0: `GET /health`, structured logging with redaction, ruff + mypy strict + pytest. Content intelligence,
correlation, graph, legal RAG and copilot modules arrive in their milestones; models are pinned in
`models/registry.yaml` with weight SHA-256.

```bash
uv sync && uv run pytest -q && uv run ruff check . && uv run mypy
```
