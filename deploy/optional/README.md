# Optional deploy pieces

These paths are not required to run Starling Lite, the Helm charts, or the GKE / AKS Agent Gateway deploy.

| Path | What it is |
|------|------------|
| [`railway/`](railway/) | Optional PaaS image and config (Railway, with the same Dockerfile usable on Fly or Render). Not a documented cluster path. |
| [`demo-cluster/`](demo-cluster/) | Optional read-only kubeconfig for a demo cluster. |

Documented cluster installs are GKE and AKS. See [`../providers/README.md`](../providers/README.md).
