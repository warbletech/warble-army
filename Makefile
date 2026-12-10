.PHONY: help hooks submodules status registry starling-lite fenward heron-ops steadyhelm test-mcp agent-demo \
	agentgateway-bin agentgateway-local agentgateway-image agentgateway-apply \
	railway-image railway-run ce-up ce-preview ce-docker ce-helm-template ce-down ce-smoke ce-status \
	ops-smoke ops-deploy sandbox-test sandbox-template provider-manifests clean

ROOT := $(abspath .)
BIN  := $(ROOT)/bin
AGW_VERSION ?= v1.4.0-beta.1
# gcp (GKE, Google Artifact Registry) is the default. azure selects AKS / ACR.
PROVIDER ?= gcp
ifeq ($(filter $(PROVIDER),gcp azure),)
$(error PROVIDER must be gcp (GKE) or azure (AKS))
endif
ifeq ($(PROVIDER),azure)
REGISTRY ?= example.azurecr.io/warble
else
REGISTRY ?= us-central1-docker.pkg.dev/warble-tech/warble
endif
RAILWAY_IMAGE ?= starling-lite:railway
CE_PORT ?= 8822

help:
	@echo "Warble Flock targets:"
	@echo "  make hooks              install .githooks"
	@echo "  make submodules         init/update submodules"
	@echo "  make status             submodule + registry status"
	@echo "  make registry           validate mcp/tools registry"
	@echo "  make fenward            build Fenward (formerly Heron Ops / SteadyHelm) → bin/"
	@echo "  make starling-lite      build Starling Lite MCP → bin/"
	@echo "  make test-mcp           tools/list smoke (stdio)"
	@echo "  make agent-demo         HTTP MCP + reflexion on bad manifest"
	@echo "  make agentgateway-bin   download agentgateway $(AGW_VERSION)"
	@echo "  make agentgateway-local starling-lite HTTP + agentgateway front door"
	@echo "  make agentgateway-image build/push starling-lite (REGISTRY, PROVIDER=gcp|azure)"
	@echo "  make agentgateway-apply kubectl apply -k overlays/\$$PROVIDER (default gcp / GKE)"
	@echo "  make provider-manifests render GKE and AKS helm + kustomize"
	@echo "  make railway-image      optional PaaS image (not the GKE/AKS path)"
	@echo "  make railway-run        run the optional PaaS image locally on :8080"
	@echo "  make ce-preview         CE dry-run: helm template + docs (no cluster write)"
	@echo "  make ce-up              CE local preview (build + MCP on :$(CE_PORT))"
	@echo "  make ce-docker          CE docker preview on :$(CE_PORT)"
	@echo "  make ce-helm-template   helm template starling-ex-ce only"
	@echo "  make ce-smoke           smoke local CE or URL=..."
	@echo "  make ce-down            stop local CE process/container"
	@echo "  make ops-smoke          smoke public Railway MCP (mcp.warbleoss.org)"
	@echo "  make ops-deploy         railway up via helper script"
	@echo "  make sandbox-test       lint/test project-sandbox chart"
	@echo "  make sandbox-template   render sandbox (PROJECT=name PROVIDER=gcp|azure)"
	@echo "  make clean              remove bin/"

hooks:
	./scripts/install-hooks.sh

submodules:
	./scripts/submodules.sh init

status:
	./scripts/submodules.sh status
	./scripts/check-mcp-registry.sh

registry:
	./scripts/check-mcp-registry.sh

# Fenward was Heron Ops (and SteadyHelm before that). The submodule path stays
# heron-ops/ until the submodules are bumped past the rename; see
# docs/FENWARD_THORNWARD_RENAME.md. heron-ops and steadyhelm remain aliases.
fenward steadyhelm heron-ops:
	mkdir -p $(BIN)
	cd heron-ops && go build -o $(BIN)/fenward .
	ln -sfn fenward $(BIN)/heron-ops
	ln -sfn fenward $(BIN)/steadyhelm
	@echo "built $(BIN)/fenward (aliases: $(BIN)/heron-ops, $(BIN)/steadyhelm)"

starling-lite: registry
	mkdir -p $(BIN)
	cd mcp/starling-lite && go mod tidy && go build -o $(BIN)/starling-lite ./cmd/starling-lite

test-mcp: starling-lite
	@echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","clientInfo":{"name":"make","version":"0"},"capabilities":{}}}' | \
	  $(BIN)/starling-lite --mode=readonly --transport=stdio --registry=$(ROOT)/mcp/tools/registry.json | head -c 400; echo
	@printf '%s\n' \
	  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","clientInfo":{"name":"t","version":"0"},"capabilities":{}}}' \
	  '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
	  | $(BIN)/starling-lite --mode=readonly --transport=stdio --registry=$(ROOT)/mcp/tools/registry.json \
	  | tail -n1 | python3 -c "import sys,json; r=json.load(sys.stdin); print('tools', len(r['result']['tools']))"

agent-demo: starling-lite
	@echo "Starting starling-lite on :8822..."
	@$(BIN)/starling-lite --mode=readonly --transport=http --addr=:8822 \
	  --registry=$(ROOT)/mcp/tools/registry.json & echo $$! > /tmp/starling-lite-demo.pid
	@sleep 1
	@python3 examples/reflexion/run.py \
	  --mcp http://127.0.0.1:8822/mcp \
	  --path shrikeops-demo/k8s/bad/root-container.yaml \
	  || true
	@kill $$(cat /tmp/starling-lite-demo.pid) 2>/dev/null || true
	@rm -f /tmp/starling-lite-demo.pid

# ── Agent Gateway (https://agentgateway.dev) ─────────────────────────────────

agentgateway-bin:
	mkdir -p $(BIN)
	@if [ -x $(BIN)/agentgateway ]; then \
	  $(BIN)/agentgateway --version 2>/dev/null || true; \
	  echo "agentgateway already at $(BIN)/agentgateway"; \
	else \
	  curl -fsSL -o $(BIN)/agentgateway \
	    "https://github.com/agentgateway/agentgateway/releases/download/$(AGW_VERSION)/agentgateway-linux-amd64"; \
	  chmod +x $(BIN)/agentgateway; \
	  echo "installed $(AGW_VERSION) → $(BIN)/agentgateway"; \
	fi

# Starts gateway only (expects starling-lite already on :8822)
agentgateway-local: agentgateway-bin
	$(BIN)/agentgateway -f $(ROOT)/deploy/agentgateway/config.local.yaml

# Pushes $(REGISTRY)/starling-lite:latest for the existing GKE manifest.
# The Helm chart does not use that tag. Its image is
# ghcr.io/warbletech/warble-army/starling-lite:<full git sha>, published by
# .github/workflows/publish-starling-lite.yml.
agentgateway-image:
	@command -v docker >/dev/null || { echo "docker required for image build"; exit 1; }
	docker build -f deploy/agentgateway/Dockerfile.starling-lite \
	  -t $(REGISTRY)/starling-lite:latest \
	  -t $(REGISTRY)/starling-lite:$(shell git rev-parse --short HEAD 2>/dev/null || echo dev) \
	  .
	docker push $(REGISTRY)/starling-lite:latest

agentgateway-apply:
	kubectl apply -k $(ROOT)/deploy/agentgateway/k8s/overlays/$(PROVIDER)
	kubectl -n warblecloud-ai rollout status deploy/agentgateway --timeout=180s || true
	kubectl -n warblecloud-ai get deploy,svc,pods -l app=agentgateway

# ── Always-on PaaS (Railway / Fly / Render) ──────────────────────────────────

railway-image:
	docker build -f $(ROOT)/deploy/optional/railway/Dockerfile -t $(RAILWAY_IMAGE) $(ROOT)
	@echo "built $(RAILWAY_IMAGE) — deploy: see deploy/optional/railway/README.md"

railway-run: railway-image
	docker run --rm -p 8080:8080 -e PORT=8080 -e STARLING_MODE=readonly $(RAILWAY_IMAGE)

ops-smoke:
	$(ROOT)/scripts/starling-lite-ops.sh smoke --url https://mcp.warbleoss.org

ops-deploy:
	$(ROOT)/scripts/starling-lite-ops.sh railway-up

# ── Starling EX Community Edition (local preview first) ──────────────────────

ce-preview: ce-helm-template
	@echo ""
	@echo "CE preview: helm template OK. Next:"
	@echo "  make ce-up          # local binary MCP on :$(CE_PORT)"
	@echo "  make ce-docker      # container MCP on :$(CE_PORT)"
	@echo "  make ce-smoke       # curl health + tools/list"
	@echo "  Public demo: https://mcp.warbleoss.org/mcp"

ce-up:
	CE_PORT=$(CE_PORT) $(ROOT)/scripts/install.sh local

ce-docker:
	CE_PORT=$(CE_PORT) $(ROOT)/scripts/install.sh docker

ce-helm-template:
	$(ROOT)/scripts/install.sh helm-template

ce-helm:
	$(ROOT)/scripts/install.sh helm

ce-smoke:
	@if [ -n "$(URL)" ]; then \
	  $(ROOT)/scripts/install.sh smoke "$(URL)"; \
	else \
	  CE_PORT=$(CE_PORT) $(ROOT)/scripts/install.sh smoke; \
	fi

ce-down:
	$(ROOT)/scripts/install.sh down

ce-status:
	$(ROOT)/scripts/install.sh status

clean:
	rm -rf $(BIN)

sandbox-test:
	./scripts/ci/test-project-sandbox.sh

PROJECT ?= demo
sandbox-template:
	helm template sbx-$(PROJECT) charts/project-sandbox --set project=$(PROJECT) \
	  -f charts/project-sandbox/values-$(PROVIDER).yaml

provider-manifests:
	./scripts/ci/test-providers.sh
