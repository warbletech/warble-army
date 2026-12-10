# Optional PaaS image (Railway / Fly / Render)

This path is **optional**. It is not the documented cluster install. GKE and AKS are the supported providers: see [`../../providers/README.md`](../../providers/README.md).

The Dockerfile here builds a public MCP process that can run on a PaaS when you are not deploying into a cluster.

```text
  Cursor / Claude / curl
           │  HTTPS
           ▼
   Railway (or Fly/Render)   ← always-on process
   starling-lite :$PORT
      ├── scan_*           (works offline — no cluster)
      ├── propose_*        (dry-run remediation)
      └── cluster_*        (optional; needs KUBECONFIG_B64)
```

The GKE demo at `starling-ex.frakma.io/lite/mcp` and an AKS install of the same chart are the cluster paths. This image does not replace them.

---

## What you get on Railway

| Capability | Without kubeconfig | With `KUBECONFIG_B64` secret |
|------------|--------------------|------------------------------|
| `tools/list`, health | ✅ | ✅ |
| ShrikeOps `scan_*` (image ships pluto, polaris, kube-score) | ✅ | ✅ |
| Dry-run remediation | ✅ | ✅ |
| Live cluster MCP (`list_pods`, …) | not listed in `tools/list`; a direct call explains scan-only mode | ✅ points at **your** cluster API |
| `scan_cluster_export` | not listed | listed only where `kubectl` is installed (not in this image) |

`/health` reports `"cluster": true|false` and the number of advertised `tools`.
For a **true vendor-neutral public demo**, leave kubeconfig unset: only scan tools.  
Cluster tools always depend on *some* Kubernetes API (yours or a small free-tier cluster).

---

## Deploy on Railway (recommended)

### A. One-click from GitHub (UI)

1. https://railway.app → **New Project** → **Deploy from GitHub repo**
2. Select **`warbletech/warble-army`** (public)
3. Settings:
   - **Root Directory:** repository root
   - **Builder:** Dockerfile
   - **Dockerfile path:** `deploy/optional/railway/Dockerfile`
4. Variables (service):

   | Name | Value |
   |------|--------|
   | `STARLING_MODE` | `readonly` |
   | `STARLING_TRANSPORT` | `http` |
   | `STARLING_REGISTRY` | `/etc/warble-army/registry.json` |
   | `PORT` | *(auto — do not hardcode if Railway injects it)* |

5. **Networking** → Generate domain (e.g. `starling-lite-production.up.railway.app`)
6. **Sleep / idle:** on free/trial tiers Railway may sleep. For always-on:
   - Use a plan that allows **no idle sleep**, or
   - Enable “Always On” / remove idle policy in service settings (wording varies by plan)

7. Smoke:

```bash
export MCP=https://YOUR-APP.up.railway.app
curl -sS "$MCP/health"
curl -sS -X POST "$MCP/mcp" \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

### B. Railway CLI

```bash
# https://docs.railway.app/guides/cli
npm i -g @railway/cli   # or: brew install railway
railway login
cd /path/to/warble-army
railway init             # link project
railway up               # uses deploy/optional/railway/railway.toml if present at root
# or:
railway up --dockerfile deploy/optional/railway/Dockerfile
railway domain
```

Copy `deploy/optional/railway/railway.toml` to repo root if your Railway project expects root-level config, **or** set Dockerfile path in the dashboard (recommended).

### Optional: live cluster tools

**Do not** put production cluster admin kubeconfigs on a public demo.

Use the read-only identity in [`deploy/optional/demo-cluster/`](../demo-cluster/README.md)
(dedicated demo cluster, `get/list/watch` only, no secrets) and its
`make-kubeconfig.sh`, then:

```bash
base64 -w0 demo.kubeconfig | railway variables set KUBECONFIG_B64=@/dev/stdin
python3 scripts/ci/starling-lite-smoke.py --url https://mcp.warbleoss.org --require-cluster
```

The image pins `STARLING_SCAN_ROOT=/srv/scan` (empty), so `scan_manifest path=...` cannot
read the kubeconfig written under `/tmp`.

---

## Continuous deployment (GitHub Actions)

[`.github/workflows/deploy-starling-lite.yml`](../../../.github/workflows/deploy-starling-lite.yml)
deploys this service whenever a push to `main` touches the paths in the root `railway.toml`
watch list (including submodule bumps of `heron-ops` / `shrikeops`), or on a manual run.

1. **image** (also on PRs): stamps `deploy/optional/railway/REVISION` with the commit, builds
   `deploy/optional/railway/Dockerfile`, runs the container, and runs
   [`scripts/ci/starling-lite-smoke.py`](../../../scripts/ci/starling-lite-smoke.py).
2. **deploy** (`production` environment, one at a time): runs
   `railway up --ci --service $RAILWAY_SERVICE`.
3. **smoke**: waits until `https://mcp.warbleoss.org/health` reports `"revision": "<sha>"`.
   It then requires `tools/list`, a complete `scan_manifest` (`incomplete: false`, graded,
   with high findings on a bad Pod), and a `propose_remediation` that names the real
   container.

One-time setup (repo **Settings → Environments → production**):

| Kind | Name | Value |
|------|------|-------|
| Secret | `RAILWAY_TOKEN` | Railway → project → **Settings → Tokens** → create a *project* token for the `production` environment |
| Variable | `RAILWAY_SERVICE` | the Starling Lite service name in that project (as shown on the Railway canvas) |
| Variable | `MCP_URL` | optional; defaults to `https://mcp.warbleoss.org` |

`WARBLE_CI_PAT` (already used by `check.yml`) is needed to check out the private submodules.
If the Railway service is also connected to this GitHub repo, turn its auto-deploy off.
Otherwise every push deploys twice.

`/health` now includes `revision` (the git commit baked in at build time; `dev` for local builds).

## Fly.io alternative

```bash
# flyctl launch --dockerfile deploy/optional/railway/Dockerfile --no-deploy
# fly.toml:
#   [http_service]
#     internal_port = 8080
#     auto_stop_machines = false
#     min_machines_running = 1
fly deploy --dockerfile deploy/optional/railway/Dockerfile
```

`min_machines_running = 1` + `auto_stop_machines = false` ≈ always-on.

## Render alternative

- New **Web Service** → Docker
- Dockerfile path: `deploy/optional/railway/Dockerfile`
- Health check: `/health`
- Instance: paid “always on” (free tier spins down)

---

## MCP client config

```json
{
  "mcpServers": {
    "warble-army": {
      "url": "https://YOUR-APP.up.railway.app/mcp"
    }
  }
}
```

Same shape as the GKE demo:

```json
{ "url": "https://starling-ex.frakma.io/lite/mcp" }
```

(`/lite/mcp` is also served for path compatibility.)

---

## Helper scripts (Linux + PowerShell)

From repo root:

```bash
# Linux / macOS
./scripts/starling-lite-ops.sh help
./scripts/starling-lite-ops.sh smoke --url https://starling-lite-production.up.railway.app
./scripts/starling-lite-ops.sh railway-up
./scripts/starling-lite-ops.sh cloudflare-dns --host mcp --zone warbleoss.org
```

```powershell
# Windows PowerShell
.\scripts\starling-lite-ops.ps1 help
.\scripts\starling-lite-ops.ps1 smoke -Url https://starling-lite-production.up.railway.app
.\scripts\starling-lite-ops.ps1 railway-up
.\scripts\starling-lite-ops.ps1 cloudflare-dns -HostName mcp -Zone warbleoss.org
```

Cloudflare needs `CLOUDFLARE_API_TOKEN` + `CLOUDFLARE_ZONE_ID` (or gcloud secrets
`cloudflare-api-token` / `cloudflare-zone-id` on Linux).

## Local Docker (parity with Railway)

```bash
# from warble-army root
docker build -f deploy/optional/railway/Dockerfile -t starling-lite:local .
docker run --rm -p 8080:8080 -e PORT=8080 starling-lite:local

curl -s localhost:8080/health
```

---

## Env reference

| Variable | Default | Meaning |
|----------|---------|---------|
| `PORT` | `8080` in image / PaaS injects | HTTP listen port |
| `STARLING_ADDR` | derived from `PORT` | Override listen addr (`:8822`) |
| `STARLING_MODE` | `readonly` | `readonly` \| `readwrite` |
| `STARLING_TRANSPORT` | set via CMD `http` on PaaS | Must be `http` on Railway |
| `STARLING_REGISTRY` | `/etc/warble-army/registry.json` | Tool registry path |
| `STARLING_NAMESPACE` | empty | Restrict cluster tools |
| `STARLING_ALLOW_NAMESPACES` | empty | Write allowlist |
| `KUBECONFIG` | empty | Path inside container |
| `KUBECONFIG_B64` | empty | Base64 kubeconfig for optional cluster tools (see `deploy/optional/demo-cluster/`) |
| `STARLING_SCAN_ROOT` / `STARLING_CHART_ROOT` | `/srv/scan` (empty) in image | Directory `path=` / `chart_path=` arguments must resolve inside |

---

## Where this fits

| Host | Use when |
|------|----------|
| **GKE** (`deploy/agentgateway/k8s/overlays/gcp`) | Default cluster path. Google Artifact Registry, NEG annotation. |
| **AKS** (`deploy/agentgateway/k8s/overlays/azure`) | Azure cluster path. Azure Container Registry, Azure load-balancer annotations. |
| **This PaaS image** | Optional process host when you are not deploying into GKE or AKS. |

Cluster installs are documented in the repository README. This directory stays available so the existing image build and workflow keep working.

---

## Security

- Public service: **always** `STARLING_MODE=readonly`.
- Never commit kubeconfigs.
- Prefer Railway **shared variables** / secrets for `KUBECONFIG_B64`.
- Rate-limit at Cloudflare / Railway if abuse appears.
- Report issues: security@warblecloud.com

## Related

- [deploy/agentgateway/README.md](../../agentgateway/README.md) — GKE and AKS path
- [mcp/starling-lite/README.md](../../../mcp/starling-lite/README.md) — binary flags
- [docs/STARLING_EX_CE.md](../../../docs/STARLING_EX_CE.md) — CE product scope  
