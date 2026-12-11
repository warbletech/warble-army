# Warble Flock

> **Naming:** *Warble Flock* is the proposed new name for the project formerly called *Warble Army* (pending LF / AAIF and maintainer sign-off, [warble-marketing#70](https://github.com/warbletech/warble-marketing/issues/70)). The repository, image, chart and Go module paths still say `warble-army` until an org admin renames them — see [`docs/RENAME.md`](docs/RENAME.md).

[![check](https://github.com/warbletech/warble-army/actions/workflows/check.yml/badge.svg)](https://github.com/warbletech/warble-army/actions/workflows/check.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/warbletech/warble-army/badge)](https://scorecard.dev/viewer/?uri=github.com/warbletech/warble-army)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

**Open flock of Kubernetes agents + MCP** — scan, observe, propose, remediate.

> Birds of a feather: **[Thornward](brand/thornward/)** (formerly ShrikeOps) hunts bad config, **[Fenward](brand/fenward/)** (formerly Heron Ops / SteadyHelm) gives agents live cluster context via MCP, **Starling EX Community** coordinates the flock (**CNCF donation planned**). Community home: **[warbleoss.org](https://warbleoss.org)**. Platform LF wing: **Frakma-X**.
This repository is the **umbrella** that wires the flock together with submodules, a stable MCP tool layout, and maintenance hooks. Child product code lives in its own repos under [github.com/warbletech](https://github.com/warbletech).

```text
  IDE / Claude / Cursor / custom agent
              │  MCP (JSON-RPC 2.0)
              ▼
     mcp/starling-lite   ← tool registry (this repo)
      ├── scan_*         → ShrikeOps
      ├── cluster_*      → Heron Ops (SteadyHelm → heron-ops)
      └── remediate_*    → dry-run patches (guardrailed)
              │
     ┌────────┼────────┐
     ▼        ▼        ▼
 ShrikeOps  Heron Ops   Starling EX CE (warbleoss.org)
  scanner   live MCP    self-host community edition
```

Public demo MCP: **[https://mcp.warbleoss.org](https://mcp.warbleoss.org)** (scan-only until a read-only demo cluster is attached, see [`deploy/demo-cluster/`](deploy/demo-cluster/README.md); `/health` shows `"cluster"`)  
Always-on PaaS deploy (Railway / Fly — independent of GKE): [`deploy/railway/README.md`](deploy/railway/README.md)  
Brand map: [`docs/BRAND.md`](docs/BRAND.md) · CE plan: [`docs/STARLING_EX_CE.md`](docs/STARLING_EX_CE.md)

---

## Submodules

| Path | Remote | Product | Role |
|------|--------|---------|------|
| [`shrikeops/`](shrikeops/) | [warbletech/thornward](https://github.com/warbletech/thornward) | **Thornward** (formerly ShrikeOps) | Manifest / Helm security scanner |
| [`shrikeops-demo/`](shrikeops-demo/) | [warbletech/thornward-demo](https://github.com/warbletech/thornward-demo) | Thornward | Golden/bad YAML + CI demo |
| [`heron-ops/`](heron-ops/) | [warbletech/fenward](https://github.com/warbletech/fenward) | **Fenward** (formerly Heron Ops) | Live Kubernetes MCP (stdio + HTTP; was SteadyHelm) |
| [`starling/`](starling/) | [warbletech/starling](https://github.com/warbletech/starling) | Starling | CLI **release channel** (binaries; full product source private) |

Umbrella-owned (not submodules):

| Path | Purpose |
|------|---------|
| [`mcp/`](mcp/) | Stable MCP tool schemas + Starling Lite facade |
| [`deploy/agentgateway/`](deploy/agentgateway/) | Agent Gateway + public `/lite` Ingress |
| [`brand/`](brand/) | Fenward + Thornward logos (legacy Heron Ops / ShrikeOps logos kept) |
| [`docs/`](docs/) | Architecture, brand, CE plan, safety |
| [`scripts/`](scripts/) | Submodule sync, hook install, checks |
| [`.githooks/`](.githooks/) | Pre-commit / commit-msg / pre-push |

---

## Quick start

> **Evaluating the project?** Follow [`QUICKSTART.md`](QUICKSTART.md): a 15-minute path from clone to a dry-run fix on a local kind cluster, or a 2-minute check against the public demo.

### 1. Clone with submodules

```bash
git clone --recurse-submodules https://github.com/warbletech/warble-army.git
cd warble-army
```

If you already cloned without submodules:

```bash
./scripts/submodules.sh init
# or: git submodule update --init --recursive
```

### 2. Install git hooks (required for contributors)

```bash
./scripts/install-hooks.sh
```

Hooks live in `.githooks/` (`core.hooksPath`). They:

- block commits that leave submodules dirty or on detached unintended SHAs without intent
- enforce [Conventional Commits](https://www.conventionalcommits.org/)
- on push, verify submodule gitlinks still resolve

### 3. Run the OSS MCP (Starling Lite — recommended)

```bash
make starling-lite
./bin/starling-lite --mode=readonly --transport=stdio \
  --registry=mcp/tools/registry.json
```

Or Fenward alone (cluster tools only; formerly Heron Ops / SteadyHelm):

```bash
make fenward
./bin/fenward --mode=readonly --transport=stdio
```

Cursor / Claude Desktop (full flock tools):

```json
{
  "mcpServers": {
    "warble-army": {
      "command": "/path/to/warble-army/bin/starling-lite",
      "args": ["--mode=readonly", "--transport=stdio", "--registry", "/path/to/warble-army/mcp/tools/registry.json"],
      "env": { "KUBECONFIG": "/home/you/.kube/config" }
    }
  }
}
```

See [`mcp/README.md`](mcp/README.md) and [`mcp/starling-lite/README.md`](mcp/starling-lite/README.md).

### 4. Reflexion agent demo

```bash
make agent-demo
# or manually:
./bin/starling-lite --transport=http --addr=:8822 &
python3 agents/reflexion/run.py --path shrikeops-demo/k8s/bad/root-container.yaml
```

### 5. Agent Gateway front door (recommended for multi-client)

[Agentgateway](https://agentgateway.dev) federates MCP, CORS, metrics, and optional LLM routing:

```bash
# Terminal A
make starling-lite
./bin/starling-lite --mode=readonly --transport=http --addr=:8822 \
  --registry=mcp/tools/registry.json

# Terminal B
make agentgateway-local
# MCP:   http://127.0.0.1:3000/mcp
# Admin: http://127.0.0.1:15000/ui/

python3 agents/reflexion/run.py --mcp http://127.0.0.1:3000/mcp \
  --path shrikeops-demo/k8s/bad/root-container.yaml
```

K8s (replaces the parked nginx stub in `warblecloud-ai`):

```bash
make agentgateway-image   # needs docker + AR push access
make agentgateway-apply
```

**Public (always-on):** [https://mcp.warbleoss.org](https://mcp.warbleoss.org)

Full docs: [`deploy/agentgateway/README.md`](deploy/agentgateway/README.md).

### 6. Scan manifests (ShrikeOps)

```bash
cd shrikeops/scanner
go run ./cmd/cli/main.go scan ../../shrikeops-demo/k8s/bad/root-container.yaml
```

---

## Leverage roadmap (OSS)

The public 6–12 month roadmap (draft, pending review) is in [ROADMAP.md](ROADMAP.md).

| Phase | What | Status |
|-------|------|--------|
| **0** | Umbrella + submodules + hooks + master docs | **done** |
| **1** | Heron Ops embed API (`pkg/mcpserver`, was SteadyHelm) | **done** |
| **2** | Starling Lite facade + public `/lite` MCP | **done** |
| **3** | Reflexion actor/critic scaffold | **scaffold** |
| **4** | Heron Ops rename + warbleoss.org CE packaging | **in progress** |
| **5** | Starling EX Community Edition on warbleoss.org | planned |
| **6** | Plugin protocol + SARIF / GitHub Checks | planned |

**SaaS boundary:** Warble Cloud login, multi-tenant score history, and private `warble-core` stay commercial. Local kubeconfig + dry-run remediations stay OSS.

---

## Maintain submodules

```bash
./scripts/submodules.sh status     # dirty? ahead/behind?
./scripts/submodules.sh update     # fetch + checkout tracked branches
./scripts/submodules.sh bump       # advance gitlinks to latest remote tips (working tree)
./scripts/submodules.sh remote-add # re-add remotes if someone nuked origin
```

Details: [`docs/MAINTAINING.md`](docs/MAINTAINING.md).

After bumping pins, commit **only** the gitlink change on this umbrella:

```bash
git add shrikeops heron-ops starling shrikeops-demo
git commit -m "chore(submodules): bump flock to latest"
```

---

## MCP tools (summary)

Authoritative registry: [`mcp/tools/registry.json`](mcp/tools/registry.json).

| Group | Examples | Backend |
|-------|----------|---------|
| **Cluster (read)** | `cluster_summary`, `list_pods`, `get_pod_logs` | SteadyHelm |
| **Cluster (write)** | `scale_deployment`, `delete_pod` | SteadyHelm (`--mode=readwrite`) |
| **Scan** | `scan_manifest`, `scan_helm` | ShrikeOps |
| **Remediate** | `propose_remediation`, `apply_remediation` | Starling Lite (dry-run default) |

Safety defaults: readonly mode, namespace allowlists, dry-run first. See [`docs/safety.md`](docs/safety.md).

### Avirka / LLM provider

`propose_remediation_llm` can ask an LLM for a patch when the built-in rules have no fix. Pick the provider
with `LLM_PROVIDER=vertex|openai|ollama|avirka` (unset = disabled). Every provider's output goes through the
same guardrails (strict parsing, denylist, re-scan, dry-run) and is never applied automatically.

**Avirka** is Warble's small Kubernetes/SRE model family (Gemma-4 E4B base + LoRA specialists). Its weights are
**not published on Hugging Face yet**; the HF link will be added here once it exists. To use an Avirka
endpoint you host yourself (OpenAI-compatible, for example vLLM):

```bash
LLM_PROVIDER=avirka AVIRKA_BASE_URL=https://<your-endpoint>/v1 AVIRKA_API_KEY=<from your secret store> \
  ./bin/starling-lite --mode=readonly --transport=stdio --registry=mcp/tools/registry.json
```

Env reference: [`mcp/starling-lite/README.md`](mcp/starling-lite/README.md). HF publishing drafts and status
(issue #19): [`docs/huggingface/`](docs/huggingface/README.md).

---

## CI

GitHub Actions (`.github/workflows/check.yml`) on every push/PR — forks get green CI without org secrets; see [`docs/CI.md`](docs/CI.md) for runners, DCO, Scorecard and CodeQL:

1. Submodule status + MCP registry validation  
2. Build **SteadyHelm** + **Starling Lite**, `tools/list` + `scan_manifest` smoke  
3. **Reflexion agent** against HTTP MCP  

```bash
# local parity
make registry && make starling-lite && make test-mcp
```

## Docs

| Doc | Description |
|-----|-------------|
| [`docs/BRAND.md`](docs/BRAND.md) | Flock brand map (Heron Ops, ShrikeOps, Starling) |
| [`docs/GOVERNANCE.md`](docs/GOVERNANCE.md) | Warble / CNCF path / Frakma-X LF wing |
| [`docs/cncf/`](docs/cncf/) | **CNCF Sandbox application draft + CoC/SECURITY** |
| [`docs/cncf/SANDBOX_CHECKLIST.md`](docs/cncf/SANDBOX_CHECKLIST.md) | **CNCF Sandbox readiness checklist** · [CNCF landscape](https://landscape.cncf.io/) |
| [`docs/CI.md`](docs/CI.md) · [`docs/RELEASING.md`](docs/RELEASING.md) · [`docs/LABELS.md`](docs/LABELS.md) | CI/forks, release process, label taxonomy · [`CHANGELOG.md`](CHANGELOG.md) |
| [`ROADMAP.md`](ROADMAP.md) | Public 6–12 month roadmap (draft, pending review) |
| [`docs/STARLING_EX_CE.md`](docs/STARLING_EX_CE.md) | Starling EX Community + CNCF donation plan |
| [`docs/HERON_OPS_RENAME.md`](docs/HERON_OPS_RENAME.md) | SteadyHelm → Heron Ops checklist |
| [`docs/FENWARD_THORNWARD_RENAME.md`](docs/FENWARD_THORNWARD_RENAME.md) | Heron Ops → Fenward, ShrikeOps → Thornward |
| [`docs/architecture.md`](docs/architecture.md) | Technical stack, OSS vs SaaS |
| [`docs/MAINTAINING.md`](docs/MAINTAINING.md) | Submodules, remotes, hooks, release pins |
| [`docs/safety.md`](docs/safety.md) | RBAC, write gates, audit |
| [`docs/huggingface/`](docs/huggingface/README.md) | Avirka on Hugging Face: draft model card, contributing guide, licence questions, status (not published yet) |
| [`docs/sandbox.md`](docs/sandbox.md) | Per-project sandbox namespace (`charts/project-sandbox`, `sandbox_project` tool) |
| [`docs/gke-pdb-unpermissive-2026-07.md`](docs/gke-pdb-unpermissive-2026-07.md) | GKE Active Assist PDB fix on `warble-cluster` |
| [`mcp/README.md`](mcp/README.md) | Tool layout + client setup |
| [`mcp/PROTOCOL.md`](mcp/PROTOCOL.md) | MCP JSON-RPC conventions for this flock |
| [`starling/INSTRUCTIONS.md`](starling/INSTRUCTIONS.md) | Product Starling setup (verify tools live) |
| [`heron-ops/README.md`](heron-ops/README.md) | Heron Ops (cluster MCP) tools & deploy |
| [`charts/starling-ex-ce/`](charts/starling-ex-ce/) | Starling EX CE Helm chart |
| [warbleoss.org](https://warbleoss.org) | Community home + Try MCP |
| [`shrikeops/README.md`](shrikeops/README.md) | Scanner install & API |

---

## Community

- Working groups: [agents](https://github.com/warbletech/community/tree/main/working-groups/agents), [k8s](https://github.com/warbletech/community/tree/main/working-groups/k8s)
- Discord · Office Hours — see [warbletech/community](https://github.com/warbletech/community)
- Product site: [warblecloud.com](https://warblecloud.com)

## Funding

**No funding campaign is live yet.** There is no GitHub Sponsors page, Open
Collective page or LFX Crowdfunding project for this project today.

The plan is to use [LFX Crowdfunding](https://crowdfunding.linuxfoundation.org/)
(no platform fee; the Linux Foundation holds and disburses funds) once the
project has a public maintainer group and a written spending policy. Funds
would not be for commercial Warble products. Until then, the most useful help is
code, reviews, docs, adopters and maintainers: see
[docs/cncf/CONTRIBUTING.md](docs/cncf/CONTRIBUTING.md) and
[ROADMAP.md](ROADMAP.md). [.github/FUNDING.yml](.github/FUNDING.yml) is a
commented placeholder, so no Sponsor button appears until a real page exists.

---

## License

- **Umbrella docs & schemas** in this repo: Apache-2.0 (unless noted).
- **Submodules:** each carries its own LICENSE (Apache-2.0 for ShrikeOps / SteadyHelm / Starling release).

© WarbleCloud, LLC.
