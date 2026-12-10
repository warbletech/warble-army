# Cloud providers

Kubernetes manifests in this repository are provider-neutral. **GCP (Google Kubernetes Engine)** is the default. **Azure (Azure Kubernetes Service)** is selected with a values file, a `provider` setting, or a kustomize overlay.

| Concern | GKE (`provider: gcp`) | AKS (`provider: azure`) |
|---------|------------------------|-------------------------|
| Registry | Google Artifact Registry (GAR), `us-central1-docker.pkg.dev/warble-tech/warble` | Azure Container Registry (ACR), `<name>.azurecr.io` |
| Load balancer | Service annotation `cloud.google.com/neg` | Service annotations `service.beta.kubernetes.io/azure-load-balancer-*` |
| Storage class | `premium-rwo` (pd-ssd) | `managed-csi` (Azure Disk CSI) |
| Workload identity | `iam.gke.io/gcp-service-account` | `azure.workload.identity/client-id` |
| Node selector | `cloud.google.com/gke-nodepool` | `kubernetes.azure.com/mode` or `agentpool` |
| Image build | [`gcp/cloudbuild.yaml`](gcp/cloudbuild.yaml) | [`azure/build.sh`](azure/build.sh) |

The published Helm image stays on GHCR. GAR and ACR are the cluster registries for the Agent Gateway deploy and for an optional `image.repository` override.

Ingress class stays `nginx` on both providers so the forward-auth contract does not change. Point Application Gateway at the chart by setting `ingress.className`.

## Helm

```bash
helm template starling-ex-ce charts/starling-ex-ce \
  --set image.tag=<published-git-sha> \
  -f charts/starling-ex-ce/values-gcp.yaml

helm template starling-ex-ce charts/starling-ex-ce \
  --set image.tag=<published-git-sha> \
  -f charts/starling-ex-ce/values-azure.yaml

helm template sbx-demo charts/project-sandbox \
  --set project=demo \
  -f charts/project-sandbox/values-azure.yaml
```

`CE_PROVIDER=azure ./scripts/install.sh helm-template` passes the matching values file. The default is `gcp`.

## Agent Gateway (kustomize)

```bash
kubectl kustomize deploy/agentgateway/k8s/overlays/gcp
kubectl kustomize deploy/agentgateway/k8s/overlays/azure

# default apply is GKE
make agentgateway-apply
PROVIDER=azure make agentgateway-apply
```

Optional workload identity, node selector, and persistence are kustomize components. They are not in the default apply. `overlays/<provider>-with-addons` renders them for validation:

```bash
kubectl kustomize deploy/agentgateway/k8s/overlays/gcp-with-addons
kubectl kustomize deploy/agentgateway/k8s/overlays/azure-with-addons
```

Replace `PROJECT_ID`, the AKS client id, `example.azurecr.io`, and the node pool name before enabling those components on a cluster.

## Check

```bash
make provider-manifests
```
