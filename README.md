# Warble Flock

> **Naming:** *Warble Flock* is the name used in these docs for the project in this repository (formerly *Warble Army*). The repository, image, chart, and Go module paths still say `warble-army`. See [`docs/RENAME.md`](docs/RENAME.md).

[![check](https://github.com/warbletech/warble-army/actions/workflows/check.yml/badge.svg)](https://github.com/warbletech/warble-army/actions/workflows/check.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/warbletech/warble-army/badge)](https://scorecard.dev/viewer/?uri=github.com/warbletech/warble-army)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

Warble Flock is an open set of Kubernetes agents and an MCP server. It scans manifests, reads cluster state, and proposes guardrailed remediations. The flock is [Thornward](brand/thornward/) (manifest and Helm scanning), [Fenward](brand/fenward/) (live cluster tools over MCP), and Starling Lite (one MCP facade in front of both). Starling EX Community is the self-hosted packaging: a Helm chart and an Agent Gateway deploy.

This repository is the umbrella. It holds the MCP tool layout, the community chart, deploy manifests, and maintenance hooks. Product code for Thornward and Fenward lives in sibling repositories under [github.com/warbletech](https://github.com/warbletech). Community home: [warbleoss.org](https://warbleoss.org).

The copyright holder and steward is **Warblecloud, LLC**. Lead maintainer: **Avinash Patil**. Contributors **Jaydip Jadeja** and **Sushant Patil** (platform engineers, docs and code review) are listed in [CONTRIBUTORS.md](CONTRIBUTORS.md).

## Features

- **Scan.** `scan_manifest` and `scan_helm` run Thornward (Pluto, Polaris, kube-score) and return a score plus findings.
- **Cluster read.** Fenward tools such as `cluster_summary`, `list_pods`, and `get_pod_logs` use the kubeconfig you pass in. They are hidden when no cluster is attached.
- **Remediate.** `propose_remediation` returns a dry-run patch. `apply_remediation` stays behind read-write mode, a namespace allowlist, and `confirm=true`.
- **One MCP server.** Starling Lite speaks MCP (stdio or HTTP) and dispatches the tool registry in [`mcp/tools/registry.json`](mcp/tools/registry.json).
- **Starling EX Community chart.** `charts/starling-ex-ce` installs that server with a read-only ClusterRole. Public Ingress refuses to render without forward auth.
- **Project sandbox.** `charts/project-sandbox` creates a restricted namespace (default-deny network, no Service account token, no PVCs) for one project task.
- **Agent Gateway.** `deploy/agentgateway` federates MCP in-cluster. GKE is the default overlay. AKS is the other overlay.
- **Provider choice.** Storage class, load-balancer annotations, workload identity, registry, and node selector are selected per provider. They are not hardcoded into the base manifests.

Commercial Warble Cloud login, multi-tenant history, and the private `warble-core` tree are outside this repository.

## Architecture

```text
  IDE / Claude / Cursor / custom agent
              │  MCP (JSON-RPC 2.0)
              ▼
     mcp/starling-lite          tool registry (this repo)
      ├── scan_*                Thornward
      ├── cluster_*             Fenward
      └── remediate_*           dry-run patches
              │
     ┌────────┼─────────────┐
     ▼        ▼             ▼
  Thornward  Fenward    Starling EX Community
  scanner    live MCP    Helm chart + Agent Gateway
                              │
                    ┌─────────┴──────────┐
                    ▼                    ▼
              GKE (default)            AKS
              GAR, NEG,                ACR, Azure LB,
              premium-rwo              managed-csi
```

| Path | Remote | Role |
|------|--------|------|
| [`shrikeops/`](shrikeops/) | [warbletech/thornward](https://github.com/warbletech/thornward) | Thornward scanner |
| [`shrikeops-demo/`](shrikeops-demo/) | [warbletech/thornward-demo](https://github.com/warbletech/thornward-demo) | Golden and bad YAML samples |
| [`heron-ops/`](heron-ops/) | [warbletech/fenward](https://github.com/warbletech/fenward) | Fenward cluster MCP |
| [`starling/`](starling/) | [warbletech/starling](https://github.com/warbletech/starling) | Starling CLI release channel |

Umbrella-owned paths: [`mcp/`](mcp/), [`charts/`](charts/), [`deploy/`](deploy/), [`brand/`](brand/), [`docs/`](docs/), [`scripts/`](scripts/).

## Quick start

Evaluating the project: [`QUICKSTART.md`](QUICKSTART.md) (public demo, or a local kind cluster and a dry-run fix).

```bash
git clone --recurse-submodules https://github.com/warbletech/warble-army.git
cd warble-army
./scripts/install-hooks.sh

make starling-lite
./bin/starling-lite --mode=readonly --transport=stdio \
  --registry=mcp/tools/registry.json
```

Fenward alone (cluster tools):

```bash
make fenward
./bin/fenward --mode=readonly --transport=stdio
```

Cursor or Claude Desktop:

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

Render the community chart (no cluster write). `image.tag` has to be a full git SHA the image workflow has published; `local` only renders:

```bash
helm template starling-ex-ce charts/starling-ex-ce \
  --set image.tag=local \
  -f charts/starling-ex-ce/values-gcp.yaml
```

## Provider selection

**GCP (Google Kubernetes Engine) is the default. Azure (Azure Kubernetes Service) is explicit.**

| | GKE (`gcp`) | AKS (`azure`) |
|--|-------------|---------------|
| Helm values | [`charts/starling-ex-ce/values-gcp.yaml`](charts/starling-ex-ce/values-gcp.yaml) | [`charts/starling-ex-ce/values-azure.yaml`](charts/starling-ex-ce/values-azure.yaml) |
| Sandbox values | [`charts/project-sandbox/values-gcp.yaml`](charts/project-sandbox/values-gcp.yaml) | [`charts/project-sandbox/values-azure.yaml`](charts/project-sandbox/values-azure.yaml) |
| Agent Gateway | [`deploy/agentgateway/k8s/overlays/gcp`](deploy/agentgateway/k8s/overlays/gcp) | [`deploy/agentgateway/k8s/overlays/azure`](deploy/agentgateway/k8s/overlays/azure) |
| Registry | Google Artifact Registry (GAR) | Azure Container Registry (ACR) |
| Service annotation | `cloud.google.com/neg` | `service.beta.kubernetes.io/azure-load-balancer-*` |
| Storage class | `premium-rwo` | `managed-csi` |
| Workload identity | `iam.gke.io/gcp-service-account` | `azure.workload.identity/client-id` |
| Node selector | `cloud.google.com/gke-nodepool` | `kubernetes.azure.com/mode` |
| Image build | [`deploy/providers/gcp/cloudbuild.yaml`](deploy/providers/gcp/cloudbuild.yaml) | [`deploy/providers/azure/build.sh`](deploy/providers/azure/build.sh) |

The base manifests under `deploy/agentgateway/k8s/base` have no cloud annotations and no registry host. Overlays add them. Helm charts keep the published image on GHCR. Set `image.repository` when the cluster should pull from GAR or ACR instead.

Ingress class stays `nginx` on both providers, because the chart's auth check is nginx `auth-url`. For Application Gateway, set `ingress.className`.

```bash
# GKE (default)
helm template starling-ex-ce charts/starling-ex-ce \
  --set image.tag=<published-git-sha> \
  -f charts/starling-ex-ce/values-gcp.yaml

kubectl kustomize deploy/agentgateway/k8s/overlays/gcp
make agentgateway-apply

# AKS
helm template starling-ex-ce charts/starling-ex-ce \
  --set image.tag=<published-git-sha> \
  -f charts/starling-ex-ce/values-azure.yaml

kubectl kustomize deploy/agentgateway/k8s/overlays/azure
PROVIDER=azure make agentgateway-apply

# Same choice for the project sandbox
helm template sbx-demo charts/project-sandbox \
  --set project=demo \
  -f charts/project-sandbox/values-azure.yaml

# Render both providers (Helm, kustomize, kubeconform when installed)
make provider-manifests
```

`CE_PROVIDER=azure ./scripts/install.sh helm-template` selects the AKS values file. The default is `gcp`.

Workload identity, a node-pool selector, and a PVC are off in the default apply. Turn them on in the Helm values (`workloadIdentity.enabled`, `nodeSelector`, `persistence.enabled`) or render the kustomize add-ons:

```bash
kubectl kustomize deploy/agentgateway/k8s/overlays/gcp-with-addons
kubectl kustomize deploy/agentgateway/k8s/overlays/azure-with-addons
```

Replace `PROJECT_ID`, the AKS client id, `example.azurecr.io`, and the node pool name before applying those add-ons. Full notes: [`deploy/providers/README.md`](deploy/providers/README.md).

## Configuration

Starling Lite flags (names unchanged):

| Flag | Default | Meaning |
|------|---------|---------|
| `--mode` | `readonly` | `readonly` or `readwrite` |
| `--transport` | `stdio` | `stdio` or `http` |
| `--registry` | | Path to `mcp/tools/registry.json` |
| `--addr` | `:8822` | HTTP listen address |

Chart values that matter for a cluster install:

| Key | Default | Meaning |
|-----|---------|---------|
| `provider` | `gcp` | `gcp` (GKE) or `azure` (AKS) |
| `image.repository` | GHCR `starling-lite` | Override with a GAR or ACR repository |
| `image.tag` | empty | Required. Full git SHA already pushed |
| `applyProviderAnnotations` | `true` | Emit NEG (GKE) or Azure LB annotations |
| `workloadIdentity.enabled` | `false` | GKE or AKS workload identity |
| `nodeSelector` | `{}` | GKE node pool or AKS agent pool |
| `persistence.enabled` | `false` | PVC using the provider storage class |
| `ingress.enabled` | `false` | Public Ingress. Requires `ingress.auth.url` |
| `mode` | `readonly` | MCP mode |

`LLM_PROVIDER=vertex|openai|ollama|avirka` enables `propose_remediation_llm`. Output still goes through the same guardrails and is not applied automatically. Env reference: [`mcp/starling-lite/README.md`](mcp/starling-lite/README.md).

```bash
make registry && make starling-lite && make test-mcp
```

Submodule maintenance: [`docs/MAINTAINING.md`](docs/MAINTAINING.md).

## Optional components

These are not required for the MCP server, the charts, or a GKE/AKS deploy. Core tool names, CLI flags, chart names, and API fields are unchanged.

| Path | What it is |
|------|------------|
| [`deploy/optional/railway/`](deploy/optional/railway/) | Optional PaaS image (Railway, Fly, or Render). Not a cluster install. |
| [`deploy/optional/demo-cluster/`](deploy/optional/demo-cluster/) | Optional read-only kubeconfig for a demo cluster. |
| [`examples/reflexion/`](examples/reflexion/) | Optional actor/critic demo. `make agent-demo` runs it. |
| `overlays/*/components/` | Optional workload identity, node selector, and persistence. |
| `overlays/*-with-addons/` | Renders those components. Not the default apply. |

`make railway-image` still builds the optional PaaS image. `make agent-demo` still runs the reflexion example.

## MCP tools

Authoritative registry: [`mcp/tools/registry.json`](mcp/tools/registry.json).

| Group | Examples | Backend |
|-------|----------|---------|
| Cluster (read) | `cluster_summary`, `list_pods`, `get_pod_logs` | Fenward |
| Cluster (write) | `scale_deployment`, `delete_pod` | Fenward (`--mode=readwrite`) |
| Scan | `scan_manifest`, `scan_helm` | Thornward |
| Remediate | `propose_remediation`, `apply_remediation` | Starling Lite (dry-run default) |

Safety defaults: readonly mode, namespace allowlists, dry-run first. See [`docs/safety.md`](docs/safety.md).

## Contributing

Contributions are welcome under the project's governance.

- [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/cncf/CONTRIBUTING.md](docs/cncf/CONTRIBUTING.md)
- Developer Certificate of Origin: `git commit -s` on every commit
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
- Security reports: [SECURITY.md](SECURITY.md)

```bash
./scripts/install-hooks.sh
make registry && make starling-lite && make test-mcp
make provider-manifests
```

Hooks in [`.githooks/`](.githooks/) enforce Conventional Commits and clean submodule pins.

## Licence

Apache License 2.0. See [LICENSE](LICENSE).

Copyright 2026 Warblecloud, LLC.

Submodules carry their own LICENSE files, also Apache-2.0 for Thornward, Fenward, and the Starling release channel.

## Governance

- [GOVERNANCE.md](GOVERNANCE.md) and [docs/GOVERNANCE.md](docs/GOVERNANCE.md) — stewardship of this repository and the commercial product
- [docs/cncf/PROJECT_GOVERNANCE.md](docs/cncf/PROJECT_GOVERNANCE.md) — project governance
- [MAINTAINERS.md](MAINTAINERS.md) — maintainers
- [CONTRIBUTORS.md](CONTRIBUTORS.md) — lead maintainer and contributors
- [docs/cncf/](docs/cncf/) — application draft, checklist, security, adopters

Warblecloud, LLC stewards this repository. Those documents describe intent and process. They do not by themselves change who holds the copyright.

## Docs

| Doc | Description |
|-----|-------------|
| [`docs/architecture.md`](docs/architecture.md) | Stack, and what stays commercial |
| [`docs/safety.md`](docs/safety.md) | RBAC, write gates, audit |
| [`docs/sandbox.md`](docs/sandbox.md) | Per-project sandbox |
| [`docs/STARLING_EX_CE.md`](docs/STARLING_EX_CE.md) | Community edition scope |
| [`docs/BRAND.md`](docs/BRAND.md) | Thornward, Fenward, Starling names |
| [`docs/CI.md`](docs/CI.md) | GitHub Actions, DCO, Scorecard |
| [`deploy/providers/README.md`](deploy/providers/README.md) | GKE and AKS selection |
| [`charts/starling-ex-ce/`](charts/starling-ex-ce/) | Community Helm chart |
| [`mcp/README.md`](mcp/README.md) | Tool layout and client setup |

## Community

- Working groups: [agents](https://github.com/warbletech/community/tree/main/working-groups/agents), [k8s](https://github.com/warbletech/community/tree/main/working-groups/k8s)
- [warbletech/community](https://github.com/warbletech/community)
- Product site: [warblecloud.com](https://warblecloud.com)
