# LawVault — one-word entry points (spec §23.2). Keep CLAUDE.md §8 in sync when targets change.
SHELL := /bin/bash
.DEFAULT_GOAL := help

COMPOSE   := docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core
# Use the WSL Flutter explicitly: WSL also inherits the Windows Flutter on PATH (ADR-002).
FLUTTER   ?= $(HOME)/sdk/flutter/bin/flutter
DART      ?= $(HOME)/sdk/flutter/bin/dart
MOBILE    := apps/mobile
# Windows-side clone used for Android builds, `flutter run` and golden tests (ADR-002).
# Per-machine values go in the git-ignored `local.mk` (see `local.mk.example`), e.g.
#   WIN_DIR = /mnt/c/Users/<you>/dev/lawvault
#   FLUTTER_WIN = C:\Users\<you>\sdk\flutter\bin\flutter.bat
-include local.mk
WIN_DIR     ?= /mnt/d/Desktop/Dev/Flutter Dev/lawvault
WIN_DIR_W   ?= $(shell wslpath -w "$(WIN_DIR)" 2>/dev/null)
FLUTTER_WIN ?= flutter
PWSH        ?= /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
# PowerShell started from WSL inherits WSL's PATH; restore the Windows one (System32, Git, JDK) first.
WIN_PATH    := \$$env:Path = [Environment]::SystemDirectory + ';' + \$$PSHOME + ';' + [Environment]::ExpandEnvironmentVariables([Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User'));
LOCALBIN  := $(HOME)/.local/bin

define todo
	@echo "not yet implemented: $(1)"
endef

.PHONY: help
help: ## List targets
	@grep -hE '^[a-zA-Z0-9_%-]+:.*?## ' $(MAKEFILE_LIST) | sort | awk 'BEGIN{FS=":.*?## "}{printf "  \033[33m%-16s\033[0m %s\n",$$1,$$2}'

# ---------------------------------------------------------------- setup
.PHONY: bootstrap
bootstrap: ## Install workspace deps, git hooks, local dev secrets, generate tokens
	git config core.hooksPath .githooks
	./scripts/install-dev-tools.sh
	./scripts/bootstrap-env.sh
	pnpm install
	cd apps/api && pnpm exec prisma generate
	pnpm tokens
	cd services/ai && uv sync
	cd $(MOBILE) && $(FLUTTER) pub get && $(DART) run build_runner build --delete-conflicting-outputs

.PHONY: tokens
tokens: ## Regenerate design tokens (CSS, Tailwind theme, Dart, fonts)
	pnpm tokens

# ---------------------------------------------------------------- stack
.PHONY: up
up: ## Start the core stack, wait until every service is healthy, apply DB migrations
	@./scripts/bootstrap-env.sh
	@bash scripts/ollama-up.sh
	@# Bind-mount sources must exist before Docker would create them as root (dev TLS proxy, step 6).
	@mkdir -p apps/web/dist infra/.data/caddy
	$(COMPOSE) up -d --build --wait --wait-timeout 300
	@$(MAKE) --no-print-directory migrate
	@$(COMPOSE) ps --format 'table {{.Service}}\t{{.Status}}'

# Host-side commands reach the stack through 127.0.0.1:$PG_HOST_PORT instead of the compose hostname.
HOST_ENV = set -a && . ./infra/.env && set +a && \
  export DATABASE_URL="$${DATABASE_URL/@postgres:5432/@127.0.0.1:$${PG_HOST_PORT:-5432}}" \
         REDIS_URL="$${REDIS_URL/redis:6379/127.0.0.1:$${REDIS_HOST_PORT:-6379}}" \
         JWT_PRIVATE_KEY_PATH="$(CURDIR)/infra/.data/keys/jwt-ed25519.pem"

.PHONY: tls-ca
tls-ca: ## Dev TLS: export the local CA root, check https://localhost:8443, print the trust steps (dev only)
	@bash scripts/tls-ca.sh

.PHONY: migrate
migrate: ## Apply committed Prisma migrations to the dev database (prisma migrate deploy)
	@$(HOST_ENV) && cd apps/api && pnpm exec prisma migrate deploy

.PHONY: seed
seed: ## Seed orgs + personas with TOTP (dev only; secrets printed once). make demo creates the demo case
	@$(HOST_ENV) && pnpm --filter @lawvault/api build >/dev/null && node apps/api/dist/scripts/seed.js

.PHONY: down
down: ## Stop the core stack (volumes are kept)
	$(COMPOSE) down

.PHONY: alerts-check
alerts-check: ## Spec §11.7: run the alert rules now, reconcile every registered item with the ledger, summarise
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/alerts-check.js

.PHONY: ollama-up
ollama-up: ## Start the user-local Ollama in the background if installed and not running (also run by make up)
	@bash scripts/ollama-up.sh

.PHONY: vault-check
vault-check: ## Dev Vault: keys survive a restart; the API token is limited to per-case Transit
	@bash scripts/vault-check.sh

.PHONY: ps
ps: ## Show core stack status
	$(COMPOSE) ps --format 'table {{.Service}}\t{{.Status}}\t{{.Ports}}'

# ---------------------------------------------------------------- tests & quality
.PHONY: test
test: ## All unit tests (TS packages, web, api, ai, mobile analyze+widget)
	pnpm -r --if-present test
	cd services/ai && uv run --inexact pytest -q
	$(MAKE) test-mobile

.PHONY: test-web
test-web: ## Web unit tests + Playwright story screenshots (dark/light) + axe
	pnpm --filter @lawvault/web test
	pnpm --filter @lawvault/web test:e2e

.PHONY: test-mobile
test-mobile: ## Flutter analyze + unit/widget tests in WSL (goldens run on Windows: make mobile-goldens)
	cd $(MOBILE) && $(FLUTTER) analyze && $(FLUTTER) test --exclude-tags golden

.PHONY: lint
lint: ## Lint + typecheck + format check across stacks
	pnpm lint
	pnpm typecheck
	pnpm format:check
	cd services/ai && uv run --inexact ruff check . && uv run --inexact ruff format --check . && uv run --inexact mypy
	cd $(MOBILE) && $(DART) format --output=none --set-exit-if-changed lib test

.PHONY: format
format: ## Format all code
	pnpm format
	cd services/ai && uv run --inexact ruff format .
	cd $(MOBILE) && $(DART) format lib test

# ---------------------------------------------------------------- API contract → clients
OPENAPI_GEN := openapitools/openapi-generator-cli:v7.28.0
DART_CLIENT := $(MOBILE)/packages/lawvault_api

.PHONY: api-client
api-client: ## zod contracts -> docs/api/openapi.yaml -> TS client + hooks (web) and Dart client (mobile)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/openapi.js docs/api/openapi.yaml
	pnpm --filter @lawvault/api-client-ts generate
	rm -rf $(DART_CLIENT)/lib
	docker run --rm -u $$(id -u):$$(id -g) -v "$(CURDIR):/local" $(OPENAPI_GEN) generate \
	  -i /local/docs/api/openapi.yaml -g dart-dio -o /local/$(DART_CLIENT) \
	  --global-property apiTests=false,modelTests=false,apiDocs=false,modelDocs=false \
	  --additional-properties=pubName=lawvault_api,serializationLibrary=json_serializable,dateLibrary=core \
	  >/dev/null
	cd $(DART_CLIENT) && $(DART) pub get >/dev/null && $(DART) run build_runner build --delete-conflicting-outputs \
	  && $(DART) format lib >/dev/null && $(DART) analyze

# ---------------------------------------------------------------- dev servers
.PHONY: web-dev
web-dev: ## Vite dev server for the React workspace (http://localhost:5173)
	pnpm --filter @lawvault/web dev

.PHONY: eval-e1
eval-e1: ## E1: BlockFECS baseline vs learned correlation (grouped CV) -> docs/evaluation/E1-learned-correlation.md
	cd services/ai && uv run --inexact --group correlation python ../../eval/harness/correlation/run_learned.py

.PHONY: correlation-train retrain
correlation-train: ## Train + register a correlation model version (synthetic labels; adds investigator labels if the API is up)
	cd services/ai && uv run --inexact --group correlation python ../../eval/harness/correlation/train_model.py
retrain: correlation-train ## Manual, versioned retrain with investigator review labels (spec §13.4 C)

.PHONY: eval-baseline
eval-baseline: ## E1 baseline: synthetic pairs -> BlockFECS rule -> docs/evaluation/E1-baseline-blockfecs.md
	cd services/ai && uv run --inexact python ../../eval/harness/correlation/run_baseline.py

.PHONY: verify-dev
verify-dev: ## Public verify portal (http://localhost:4174)
	pnpm --filter @lawvault/verify-portal dev

.PHONY: storybook
storybook: ## Storybook design-system gallery (http://localhost:6006)
	pnpm --filter @lawvault/web storybook

# ---------------------------------------------------------------- mobile (Windows host, ADR-002)
.PHONY: mobile-sync
mobile-sync: ## Mirror apps/mobile into the Windows copy ($$WIN_DIR, set in local.mk)
	@mkdir -p "$(WIN_DIR)/apps"
	rsync -a --delete \
	  --exclude build/ --exclude .dart_tool/ --exclude android/.gradle/ --exclude android/local.properties \
	  --exclude .flutter-plugins --exclude .flutter-plugins-dependencies --exclude '**/failures/' \
	  $(MOBILE)/ "$(WIN_DIR)/apps/mobile/"
	@mkdir -p "$(WIN_DIR)/packages/contracts"
	rsync -a --delete packages/contracts/test-vectors/ "$(WIN_DIR)/packages/contracts/test-vectors/"  # read by test/core/jcs_test.dart

.PHONY: mobile-run
mobile-run: mobile-sync ## flutter run (dev flavour) on the phone connected to Windows; forwards the phone's :3000 to the dev API
	$(PWSH) -NoProfile -Command "$(WIN_PATH) cd '$(WIN_DIR_W)\\apps\\mobile'; try { & adb reverse tcp:3000 tcp:3000 } catch { Write-Warning 'adb is not on PATH: run  adb reverse tcp:3000 tcp:3000  so the app can reach the API' }; & '$(FLUTTER_WIN)' pub get; & '$(FLUTTER_WIN)' run -t lib/main_dev.dart"

.PHONY: mobile-goldens
mobile-goldens: mobile-sync ## Regenerate + verify Flutter goldens on Windows, copy PNGs back
	$(PWSH) -NoProfile -Command "$(WIN_PATH) cd '$(WIN_DIR_W)\\apps\\mobile'; & '$(FLUTTER_WIN)' pub get; & '$(FLUTTER_WIN)' test --tags golden --update-goldens; if (\$$LASTEXITCODE -ne 0) { exit 1 }; & '$(FLUTTER_WIN)' test --tags golden"
	rsync -a --include '*/' --include '*.png' --exclude '*' --exclude '**/failures/' "$(WIN_DIR)/apps/mobile/test/" $(MOBILE)/test/

.PHONY: test-mobile-goldens
test-mobile-goldens: mobile-sync ## Verify goldens on Windows without updating them
	$(PWSH) -NoProfile -Command "$(WIN_PATH) cd '$(WIN_DIR_W)\\apps\\mobile'; & '$(FLUTTER_WIN)' pub get; & '$(FLUTTER_WIN)' test --tags golden"

.PHONY: mobile-apk
mobile-apk: mobile-sync ## Build a debug APK on Windows
	$(PWSH) -NoProfile -Command "$(WIN_PATH) cd '$(WIN_DIR_W)\\apps\\mobile'; & '$(FLUTTER_WIN)' build apk --debug -t lib/main_dev.dart"

# ---------------------------------------------------------------- later milestones (stubs)
.PHONY: fabric-up fabric-down fabric-reset test-cc demo e2e anchor-now anchor-deploy anchor-check audit-check
fabric-up: ## 3-org Fabric network + chaincode (needs `make up`); redeploys when the chaincode changed
	blockchain/fabric/network/network.sh up
fabric-down: ## Stop the Fabric network (keeps ledgers)
	blockchain/fabric/network/network.sh down
fabric-reset: ## Remove the Fabric network, ledgers and generated identities
	blockchain/fabric/network/network.sh reset
test-cc: ## Chaincode tests (Go)
	cd blockchain/fabric/chaincode/lawvault && go vet ./... && go test -cover ./...
capture-check: ## P2.1 acceptance on the running stack: signed capture, tampering, revocation, TSA token
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/capture-check.js

tsa-verify: ## Verify an item's RFC 3161 token with openssl, independently of the API: make tsa-verify EV=LV-EV-2026-000001
	@test -n "$(EV)" || { echo "usage: make tsa-verify EV=<evidence code>"; exit 1; }
	bash scripts/tsa-verify.sh "$(EV)"

demo: ## Phase-1 demo end to end on the running stack (needs make up, fabric-up, seed): < 10 min
	$(COMPOSE) up -d --build api >/dev/null
	bash scripts/wait-healthy.sh lawvault-api-1
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/demo.js
e2e: ## Playwright journeys on the built web app (mocked API): cases, custody, compliance, reviews, shell + axe
	pnpm --filter @lawvault/web test:e2e

.PHONY: storage-orphans
storage-orphans: ## Step 8: REPORT ONLY of IPFS pins / S3 versions nothing references, older than ORPHAN_MIN_AGE_DAYS (7)
	pnpm --filter @lawvault/api build >/dev/null
	@$(HOST_ENV) && export IPFS_CLUSTER_URL=http://127.0.0.1:9094 S3_ENDPOINT=http://127.0.0.1:9000 \
	  ORPHAN_MIN_AGE_DAYS=$(or $(ORPHAN_MIN_AGE_DAYS),7) && node apps/api/dist/scripts/storage-orphans.js

.PHONY: sim-tamper sim-outage sim-outage-end sim-missing sim-corrupt sim-insider
sim-tamper: ## Tamper both stored copies of one evidence item (dev): make sim-tamper EV=LV-EV-2026-000001
	$(COMPOSE) exec -T api node dist/scripts/sim-tamper.js $(EV)
sim-outage: ## P3.7: stop both IPFS (Kubo) nodes; end it with make sim-outage-end
	scripts/sim/ipfs_outage.sh stop
sim-outage-end: ## P3.7: start the IPFS nodes again
	scripts/sim/ipfs_outage.sh start
sim-missing: ## P3.7: delete the S3 replica of one item: make sim-missing EV=LV-EV-2026-000001
	scripts/sim/delete_object.sh $(EV)
sim-corrupt: ## P3.7: flip one byte of the S3 replica of one item: make sim-corrupt EV=LV-EV-2026-000001
	scripts/sim/corrupt_replica.sh $(EV)
sim-insider: ## P4.2: a supervisor bulk-opens unrelated sealed items; checks the flag, reasons and alerts
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/sim-insider.js; s=$$?; pnpm exec prettier --log-level warn --write 'docs/evaluation/insider-sim.*'; exit $$s

.PHONY: eval-E9
eval-E9: ## P4.1 E9 copilot grounding on the running stack (synthetic fixture; E9_LABEL=x names the output)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/eval-e9.js; s=$$?; pnpm exec prettier --log-level warn --write 'docs/evaluation/E9-copilot*'; exit $$s
.PHONY: eval-E4 eval-E5 eval-E6 eval-E10
eval-E4: ## P4.3 E4 ledger performance with Hyperledger Caliper on the dev Fabric network (adds synthetic items; no reset)
	cd eval/harness/caliper && test -d node_modules/@hyperledger/fabric-gateway || (npm ci --no-audit --no-fund && npx caliper bind --caliper-bind-sut fabric:2.5)
	cd eval/harness/caliper && rm -rf out && npm run --silent e4 && node summarize.mjs
	pnpm exec prettier --log-level warn --write 'docs/evaluation/E4-*'
eval-E5: ## P4.3 E5 integrity & custody on the running stack (modified / missing / corrupt / DB edit / history edits / gaps)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/eval-e5.js; s=$$?; pnpm exec prettier --log-level warn --write 'docs/evaluation/E5-*'; exit $$s
eval-E6: ## P4.3 E6 authorization & audit on the running stack (role matrix, revocation, forged tokens, approval bypass)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/eval-e6.js; s=$$?; pnpm exec prettier --log-level warn --write 'docs/evaluation/E6-*'; exit $$s
eval-E10: ## P3.7 E10 resilience on the running stack: outage / missing / corrupt detected separately, recovered
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/eval-e10.js

.PHONY: eval-E1 eval-E2 eval-E3 eval-E7 eval-E8
eval-E1: eval-e1 ## E1 correlation (same as eval-e1)
eval-E2: eval-e2 ## E2 graph scale (same as eval-e2)
eval-E3: eval-e3-tamper ## E3 tamper screening (same as eval-e3-tamper)
eval-E8: eval-e8 ## E8 legal retrieval (same as eval-e8; needs the gold questions in eval/datasets/e8)
eval-E7: ## E7 offline sync on the running stack: faults on the phone's sync protocol (E7_N, E7_SEED)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/eval-e7.js; s=$$?; pnpm exec prettier --log-level warn --write 'docs/evaluation/E7-*'; exit $$s

.PHONY: ai-worker
ai-worker: ## P2.3 content-analysis worker on the host (Tesseract, ffmpeg, exiftool and the pinned weights live here)
	cd services/ai && uv run --inexact --group content --group correlation python -m lawvault_ai.content.worker

.PHONY: ai-worker-up ai-worker-down
ai-worker-up: ## Content-analysis worker as a container (profile ai-heavy, 3 GB limit; weights mounted read-only)
	docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core --profile ai-heavy up -d --build ai-worker
	@docker logs --tail 5 lawvault-ai-worker-1

ai-worker-down: ## Stop the containerised worker (the host `make ai-worker` is unaffected)
	docker compose -f infra/docker-compose.yml --env-file infra/.env --profile core --profile ai-heavy stop ai-worker

.PHONY: analysis-check
analysis-check: ## P2.3 acceptance on the running stack: photo/video/text fixtures through content analysis (needs make ai-worker)
	pnpm --filter @lawvault/api build >/dev/null
	cd services/ai && uv run --inexact --group content python ../../scripts/analysis-fixtures.py ../../infra/.data/analysis-fixtures
	node apps/api/dist/scripts/analysis-check.js infra/.data/analysis-fixtures

.PHONY: legal-ingest
legal-ingest: ## P3.3: load the statutes in docs/legal/sources.yaml (refuses files whose SHA-256 differs; REPARSE=1 rebuilds rows after a parser change)
	@$(HOST_ENV) && pnpm --filter @lawvault/api build >/dev/null && LAWVAULT_ROOT=$(CURDIR) node apps/api/dist/scripts/legal-ingest.js $(if $(REPARSE),--reparse,)

.PHONY: eval-e8
eval-e8: ## E8 legal retrieval (Recall@k, MRR, citation validity) on the ingested corpus -> eval/results/e8_legal.json (E8_SET=draft: the unreviewed draft set)
	@$(HOST_ENV) && pnpm --filter @lawvault/api build >/dev/null && LAWVAULT_ROOT=$(CURDIR) E8_SET=$(E8_SET) node apps/api/dist/scripts/eval-e8.js

.PHONY: tamper-check eval-e3-tamper
tamper-check: ## P2.6 acceptance on the running stack: injected metadata inconsistencies flagged for review (needs make ai-worker)
	pnpm --filter @lawvault/api build >/dev/null
	cd services/ai && uv run --inexact --group content python ../../scripts/tamper-fixtures.py ../../infra/.data/tamper-fixtures
	node apps/api/dist/scripts/tamper-check.js infra/.data/tamper-fixtures

eval-e3-tamper: ## E3 (tamper part): ELA false-positive / detection rates on synthetic JPEGs -> docs/evaluation/E3-tamper-screening.md
	cd services/ai && uv run --inexact --group content python ../../eval/harness/tamper/run_e3_tamper.py

.PHONY: compliance-check
compliance-check: ## P3.4 acceptance on the running stack: missing BNSS s.105 recording -> warning; leaves a demo case
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/compliance-check.js

.PHONY: dossier-check
anchor-deploy: ## P3.6: deploy LawVaultAnchor to Polygon Amoy (key read from infra/.env, never printed)
	cd blockchain/anchor && $(HOME)/.foundry/bin/forge build >/dev/null
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/anchor-deploy.js

anchor-now: ## P3.6: anchor the ledger events not yet anchored (Anchor now)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/anchor-check.js --run-only

anchor-check: ## P3.6 acceptance on the running stack: anchor, confirm on Amoy, check the proof like the portal
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/anchor-check.js

audit-check: ## Audit batches verified against Fabric, their roots anchored on Amoy, OTS receipts, approval policy on the ledger
	pnpm --filter @lawvault/api build >/dev/null
	@$(HOST_ENV) && node apps/api/dist/scripts/audit-check.js

dossier-check: ## P3.5 acceptance on the running stack: dossier PDF + manifest verified like a recipient would
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/dossier-check.js

.PHONY: graph-check eval-e2 neo4j-profile
graph-check: ## P2.5 acceptance on the running stack: case graph through the API, every edge traceable (after analysis-check)
	pnpm --filter @lawvault/api build >/dev/null
	node apps/api/dist/scripts/graph-check.js

neo4j-profile: ## Step 8: profile the Neo4j case read (old vs current) at N = 2 000 -> docs/evaluation/neo4j-case-read.md
	cd services/ai && uv run --inexact --group correlation python ../../eval/harness/graph/profile_case_read.py

eval-e2: ## E2: candidate retrieval + graph vs all-pairs at N = 10..2000 -> docs/evaluation/E2-graph-scale.md
	cd services/ai && uv run --inexact --group correlation python ../../eval/harness/graph/run_e2.py
