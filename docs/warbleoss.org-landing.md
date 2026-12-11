# warbleoss.org — landing content (source of truth for copy)

Implement on [github.com/warbletech/warbleoss.org](https://github.com/warbletech/warbleoss.org).

---

## Banner

**warble-flock** — preparing a **CNCF Sandbox** application · **Frakma-X** — Linux Foundation wing for platform / LLMOps

---

## Hero

**Warble OSS**  
Open-source Kubernetes agent ops

Scan with **Thornward**. Observe with **Fenward**. Coordinate with **warble-flock**.  
Birds of a feather — self-hosted, no lock-in. Adapt and extend the flock under Apache-2.0.

Pills:

- CNCF Sandbox — application in preparation  
- Frakma-X · LF wing (forming)  
- Self-host CE · no phone-home  

CTAs: [Try MCP live](https://mcp.warbleoss.org) · [Get the flock](https://github.com/warbletech/warble-army) · Easy first PR

---

## The flock

### Thornward
Security scanner for manifests and Helm.  
→ https://github.com/warbletech/thornward

### Fenward
Kubernetes MCP server. Live pods, logs, events, metrics for any agent IDE.  
→ https://github.com/warbletech/fenward

### warble-flock
Self-hosted CE: Starling Lite + Fenward + Thornward, one chart.  
Preparing a CNCF Sandbox application (Warblecloud, LLC stewards until any acceptance).  
→ warble-army `charts/starling-ex-ce` · GOVERNANCE.md

---

## Easy places to start (contributor funnel)

| Track | Repos | Why |
|-------|-------|-----|
| Good first | thornward-demo, thornward, fenward | Small surface, fixtures, flags, docs |
| Docs / site | warbleoss.org, community | No cluster required |

---

## Install (preview)

```bash
git clone --recurse-submodules https://github.com/warbletech/warble-army.git
cd warble-army && make starling-lite
./bin/starling-lite --mode=readonly --transport=http --addr=:8822
```

Live demo: `https://mcp.warbleoss.org`

Helm:

```bash
helm upgrade --install starling-ex-ce ./charts/starling-ex-ce \
  --namespace warble-army --create-namespace
```

---

## Foundations

| | **warble-flock** | **Frakma-X** |
|--|----------------|-----------|
| Layer | Agent ↔ cluster ops (MCP) | Platform / LLMOps openness |
| Path | **CNCF Sandbox application in preparation** | **Linux Foundation wing** |
| Today | warbleoss.org + public Warble Flock repos | Not part of this repository |
| Funding later | LFX after Sandbox + community | LF program / separate fund |

## Community

- Discord Office Hours: Saturday 7–8 PM IST — https://discord.gg/kAfR57mVDX  
- RFCs / WGs / showcase — github.com/warbletech/community  

## Support / crowdfunding

- **Now:** use CE, PRs, adopters list, stars  
- **Next:** [LFX Crowdfunding](https://crowdfunding.lfx.linuxfoundation.org/) after 100% public OSS + multi-contributor traction  
- **Enterprise (optional):** warblecloud.com · frakma.io/enterprise  

## Commercial

Need multi-tenant SaaS, GitHub App, or managed FRAKMA?  
→ [warblecloud.com](https://warblecloud.com) · [frakma.io/enterprise](https://frakma.io/enterprise)

Community stays free and self-hosted. No license phone-home.
