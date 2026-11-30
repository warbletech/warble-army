# Starling EX Community (warbleoss.org)

> **The public 6–12 month roadmap now lives in [ROADMAP.md](../ROADMAP.md).** This page is kept so older links still work. It is a draft technical scope note, not the AAIF / CNCF roadmap file.

**Status:** Community Edition live (chart + demo); **CNCF donation planned**  
**Home:** [warbleoss.org](https://warbleoss.org)  
**Demo MCP (today):** [https://starling-ex.frakma.io/lite/mcp](https://starling-ex.frakma.io/lite/mcp)  
**Governance:** [GOVERNANCE.md](GOVERNANCE.md) — Warble steward today; **plan to donate Starling EX Community to CNCF**. Platform LF work is **Frakma-X**, not this project.

## What CE is

**Starling EX Community** (also “Starling EX CE”) is the self-hosted, Apache-2.0 (or equivalent) open flock for Kubernetes agent ops:

| Include in CE | Keep commercial (Warble Cloud) |
|---------------|--------------------------------|
| **Heron Ops** (cluster MCP) | Multi-tenant Starling Cloud control plane |
| **ShrikeOps** scanner CLI + server | Hosted score history, GitHub App SaaS |
| **Starling Lite** MCP facade + registry | Org SSO, billing, private Brain graph |
| Agent Gateway configs (agentgateway.dev) | Managed multi-cluster mesh |
| Reflexion actor/critic **scaffold** | Managed LLM routing / eval fleet |
| Helm / Kustomize install on any CNCF cluster | SLA, enterprise support |
| Docs + Office Hours via community | Private warble-core product source |

CE is **not** a thin open-core tease of every Starling Cloud API. It is a complete local/self-host path: scan → observe → propose → (optional) apply with guardrails.

## Proposed repo layout (warbleoss.org era)

```text
warbletech/warble-army          # umbrella (submodules + MCP registry) — exists
warbletech/shrikeops            # ShrikeOps — exists (public)
warbletech/heron-ops            # Heron Ops (was SteadyHelm) — public
warble-army/charts/starling-ex-ce  # CE packaging: Helm chart — exists
warbletech/starling             # product release channel (binaries) — optional CE binaries later
# Future CNCF org transfer: project name TBD with TOC
```

Website:

```text
warbleoss.org/
  /                          # flock home, birds, download
  /docs                      # install Heron Ops + ShrikeOps + Lite
  /starling-ex               # CE product page
  /community                 # Discord, Office Hours, RFCs
  /license                   # Apache-2.0 / dual-license notes
```

## Install story (target UX)

```bash
# From clone (works today)
git clone --recurse-submodules https://github.com/warbletech/warble-army.git
cd warble-army
make ce-preview    # dry-run
make ce-up         # local MCP :8822
make ce-smoke

# Or Helm on a cluster you own
./scripts/install.sh helm-template
# CE_IMAGE_TAG=<published-git-sha> CE_FORCE=1 ./scripts/install.sh helm
```

`<published-git-sha>` is not a tag. The chart image repository is `ghcr.io/warbletech/warble-army/starling-lite`. `.github/workflows/publish-starling-lite.yml` pushes only the full git commit SHA, and only after it runs on `main` or by hand. No SHA has been pushed. `image.tag` is empty until then. Cluster install fails closed without `CE_IMAGE_TAG`.

Intended anonymous OCI install, after the chart package and the image tag both exist and are public. Not verified:

```bash
helm pull oci://ghcr.io/warbletech/charts/starling-ex-ce --version 0.1.1
helm upgrade --install starling-ex-ce \
  oci://ghcr.io/warbletech/charts/starling-ex-ce \
  --version 0.1.1 \
  --namespace warble-army --create-namespace \
  --set image.tag=<published-git-sha>
```

Chart `0.1.1` is not published yet. Do not point pulls at `registry.frakma.io`. `https://warbleoss.org/install.sh` and `https://warbleoss.org/charts` are still planned and are not this install path.

```bash
# Hosted always-on (no install)
curl -sS https://mcp.warbleoss.org/health
```

Exposes:

- MCP: `http://127.0.0.1:8822/mcp` (local) or Service/Ingress  
- Hosted: https://mcp.warbleoss.org/mcp  
- Optional Agent Gateway admin UI  
- ShrikeOps scan tools via Starling Lite

## Phased roadmap

### Phase A — Brand & rename (now)

- [x] Flock brand map (`docs/BRAND.md`)
- [x] Heron Ops + ShrikeOps logo marks
- [x] Document SteadyHelm → Heron Ops transition
- [x] Rename GitHub repo `steadyhelm` → `heron-ops`
- [x] Binary alias: `heron-ops` primary, `steadyhelm` symlink
- [x] warbleoss.org landing (GitHub Pages)

### Phase B — CE package

- [x] Helm chart `charts/starling-ex-ce` bundling starling-lite + heron-ops SA/RBAC
- [x] `install.sh` / `make ce-up` (local + docker preview; helm guarded)
- [x] `make ce-preview` helm template dry-run
- [x] Public docs site content for warbleoss.org
- [ ] Good first issues + CONTRIBUTING under CE repos

### Phase C — Community loop

- [ ] Discord / Office Hours linked from warbleoss.org
- [ ] RFC process (reuse `warbletech/community`)
- [ ] Showcase: “powered by Starling EX Community”
- [ ] Optional dual-track: CE tags vs Starling Cloud releases

### Phase D — CNCF donation path

- [ ] Maintainer set + SECURITY.md + CoC on CE surfaces
- [ ] Adopters list
- [ ] Trademark plan (Community vs commercial Starling)
- [ ] Sandbox proposal draft for CNCF TOC / TAG Runtime or App Delivery
- [ ] Coordinate messaging with **Frakma-X** (LF wing)—no foundation mix-up

## License stance

- Prefer **Apache-2.0** for CE components (aligned with ShrikeOps / SteadyHelm today).  
- CLA/DCO as used on warbletech repos.  
- Commercial add-ons stay out of CE git history (no API keys, no proprietary Brain dumps).

## Boundary with frakma.io / warblecloud.com

| Surface | Audience |
|---------|----------|
| warbleoss.org | Open source users, contributors |
| starling-ex.frakma.io/lite | Live CE-compatible MCP demo |
| warblecloud.com | Paid Starling Cloud / Enterprise |
| frakma.io | FRAKMA platform, enterprise MLOps |

## Success metrics (CE)

1. `helm install` → working `tools/list` in &lt; 15 minutes on a clean cluster.  
2. External contributors land a PR in Heron Ops or ShrikeOps within first month of launch.  
3. Clear upgrade path documented: CE → Starling Cloud (optional, never required).
