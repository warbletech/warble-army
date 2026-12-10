#!/usr/bin/env bash
# Render Helm charts and Agent Gateway kustomize overlays for gcp (GKE) and azure (AKS).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

die() { echo "test-providers: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "missing: $1"; }

need helm

if command -v kustomize >/dev/null 2>&1; then
  kbuild() { kustomize build "$1"; }
elif command -v kubectl >/dev/null 2>&1; then
  kbuild() { kubectl kustomize "$1"; }
else
  die "kustomize or kubectl required"
fi

kubeconform_bin=""
if command -v kubeconform >/dev/null 2>&1; then
  kubeconform_bin="kubeconform"
fi

render_k() {
  local name="$1" dir="$2"
  kbuild "$dir" > "/tmp/provider-${name}.yaml"
  echo "rendered kustomize ${name} ($(wc -l < "/tmp/provider-${name}.yaml") lines)"
}

assert_has() {
  local file="$1" needle="$2"
  grep -Eq -- "$needle" "$file" || die "missing /$needle/ in $file"
}

assert_lacks() {
  local file="$1" needle="$2"
  if grep -qF -- "$needle" "$file"; then
    die "unexpected [$needle] in $file"
  fi
}

CE="$ROOT/charts/starling-ex-ce"
SBX="$ROOT/charts/project-sandbox"
TAG=(--set image.tag=local)

echo "==> starling-ex-ce default is GKE"
helm template t "$CE" "${TAG[@]}" > /tmp/provider-ce-default.yaml
assert_has /tmp/provider-ce-default.yaml 'warblecloud.com/platform: "?gke"?'
assert_has /tmp/provider-ce-default.yaml 'cloud\.google\.com/neg:'
assert_has /tmp/provider-ce-default.yaml 'premium-rwo'
assert_has /tmp/provider-ce-default.yaml 'ghcr.io/warbletech/warble-army/starling-lite:local'
assert_lacks /tmp/provider-ce-default.yaml 'us-central1-docker.pkg.dev'
assert_lacks /tmp/provider-ce-default.yaml 'azure-load-balancer'

echo "==> starling-ex-ce values-gcp.yaml"
helm template t "$CE" "${TAG[@]}" -f "$CE/values-gcp.yaml" > /tmp/provider-ce-gcp.yaml
assert_has /tmp/provider-ce-gcp.yaml 'warblecloud.com/platform: "?gke"?'
assert_has /tmp/provider-ce-gcp.yaml 'cloud\.google\.com/neg:'
assert_lacks /tmp/provider-ce-gcp.yaml 'us-central1-docker.pkg.dev'

echo "==> starling-ex-ce values-azure.yaml"
helm template t "$CE" "${TAG[@]}" -f "$CE/values-azure.yaml" > /tmp/provider-ce-azure.yaml
assert_has /tmp/provider-ce-azure.yaml 'warblecloud.com/platform: "?aks"?'
assert_has /tmp/provider-ce-azure.yaml 'service\.beta\.kubernetes\.io/azure-load-balancer-internal:'
assert_has /tmp/provider-ce-azure.yaml 'managed-csi'
assert_lacks /tmp/provider-ce-azure.yaml 'cloud.google.com/neg:'
assert_lacks /tmp/provider-ce-azure.yaml 'premium-rwo'
assert_lacks /tmp/provider-ce-azure.yaml 'us-central1-docker.pkg.dev'

echo "==> starling-ex-ce persistence and workload identity"
helm template t "$CE" "${TAG[@]}" -f "$CE/values-gcp.yaml" \
  --set persistence.enabled=true \
  --set workloadIdentity.enabled=true \
  --set workloadIdentity.gcpServiceAccount=starling-lite@PROJECT_ID.iam.gserviceaccount.com \
  > /tmp/provider-ce-gcp-addons.yaml
assert_has /tmp/provider-ce-gcp-addons.yaml 'storageClassName: "?premium-rwo"?'
assert_has /tmp/provider-ce-gcp-addons.yaml 'iam\.gke\.io/gcp-service-account:'

helm template t "$CE" "${TAG[@]}" -f "$CE/values-azure.yaml" \
  --set persistence.enabled=true \
  --set workloadIdentity.enabled=true \
  --set workloadIdentity.azureClientId=00000000-0000-0000-0000-000000000000 \
  --set 'nodeSelector.kubernetes\.azure\.com/mode=user' \
  > /tmp/provider-ce-azure-addons.yaml
assert_has /tmp/provider-ce-azure-addons.yaml 'storageClassName: "?managed-csi"?'
assert_has /tmp/provider-ce-azure-addons.yaml 'azure\.workload\.identity/client-id:'
assert_has /tmp/provider-ce-azure-addons.yaml 'kubernetes\.azure\.com/mode: "?user"?'
assert_lacks /tmp/provider-ce-azure-addons.yaml 'iam.gke.io/gcp-service-account:'

if helm template t "$CE" "${TAG[@]}" --set provider=other >/tmp/provider-ce-bad.txt 2>&1; then
  die "provider=other should fail"
fi
grep -q 'provider must be gcp' /tmp/provider-ce-bad.txt || die "bad provider error text"

echo "==> project-sandbox"
helm template t "$SBX" --set project=demo -f "$SBX/values-gcp.yaml" > /tmp/provider-sbx-gcp.yaml
assert_has /tmp/provider-sbx-gcp.yaml 'warblecloud.com/platform: "?gke"?'
assert_has /tmp/provider-sbx-gcp.yaml 'premium-rwo'
assert_has /tmp/provider-sbx-gcp.yaml 'persistentvolumeclaims: "0"'
assert_lacks /tmp/provider-sbx-gcp.yaml 'us-central1-docker.pkg.dev'

helm template t "$SBX" --set project=demo -f "$SBX/values-azure.yaml" > /tmp/provider-sbx-azure.yaml
assert_has /tmp/provider-sbx-azure.yaml 'warblecloud.com/platform: "?aks"?'
assert_has /tmp/provider-sbx-azure.yaml 'managed-csi'
assert_lacks /tmp/provider-sbx-azure.yaml 'premium-rwo'
assert_lacks /tmp/provider-sbx-azure.yaml 'cloud.google.com/neg:'

if helm template t "$SBX" --set project=demo --set provider=other >/tmp/provider-sbx-bad.txt 2>&1; then
  die "sandbox provider=other should fail"
fi

echo "==> agentgateway kustomize"
AG="$ROOT/deploy/agentgateway/k8s/overlays"
render_k gcp "$AG/gcp"
render_k azure "$AG/azure"
render_k gcp-addons "$AG/gcp-with-addons"
render_k azure-addons "$AG/azure-with-addons"

assert_has /tmp/provider-gcp.yaml 'us-central1-docker.pkg.dev/warble-tech/warble/starling-lite:6c6505f'
assert_has /tmp/provider-gcp.yaml 'cloud\.google\.com/neg:'
assert_has /tmp/provider-gcp.yaml 'warblecloud.com/platform: gke'
assert_lacks /tmp/provider-gcp.yaml 'example.azurecr.io'
assert_lacks /tmp/provider-gcp.yaml 'azure-load-balancer'

assert_has /tmp/provider-azure.yaml 'example.azurecr.io/warble/starling-lite:6c6505f'
assert_has /tmp/provider-azure.yaml 'service\.beta\.kubernetes\.io/azure-load-balancer-internal:'
assert_has /tmp/provider-azure.yaml 'warblecloud.com/platform: aks'
assert_lacks /tmp/provider-azure.yaml 'us-central1-docker.pkg.dev'
assert_lacks /tmp/provider-azure.yaml 'cloud.google.com/neg:'

assert_has /tmp/provider-gcp-addons.yaml 'storageClassName: premium-rwo'
assert_has /tmp/provider-gcp-addons.yaml 'iam\.gke\.io/gcp-service-account:'
assert_has /tmp/provider-gcp-addons.yaml 'cloud\.google\.com/gke-nodepool: default-pool'

assert_has /tmp/provider-azure-addons.yaml 'storageClassName: managed-csi'
assert_has /tmp/provider-azure-addons.yaml 'azure\.workload\.identity/client-id:'
assert_has /tmp/provider-azure-addons.yaml 'kubernetes\.azure\.com/mode: user'
assert_has /tmp/provider-azure-addons.yaml 'azure.workload.identity/use: "true"'

if [[ -n "$kubeconform_bin" ]]; then
  echo "==> kubeconform"
  for f in /tmp/provider-ce-default.yaml /tmp/provider-ce-gcp.yaml /tmp/provider-ce-azure.yaml \
           /tmp/provider-ce-gcp-addons.yaml /tmp/provider-ce-azure-addons.yaml \
           /tmp/provider-sbx-gcp.yaml /tmp/provider-sbx-azure.yaml \
           /tmp/provider-gcp.yaml /tmp/provider-azure.yaml \
           /tmp/provider-gcp-addons.yaml /tmp/provider-azure-addons.yaml; do
    "$kubeconform_bin" -strict -summary -kubernetes-version 1.31.0 "$f" || die "kubeconform failed on $f"
  done
else
  echo "kubeconform not installed; skipped schema validation"
fi

echo "ok: gcp and azure manifests"
