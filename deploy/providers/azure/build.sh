#!/usr/bin/env bash
# Build the Agent Gateway image into Azure Container Registry (ACR) for AKS.
# GCP (GKE) counterpart: deploy/providers/gcp/cloudbuild.yaml (Google Artifact Registry).
#
#   ACR=myregistry TAG=6c6505f ./deploy/providers/azure/build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
ACR="${ACR:?set ACR to the registry name (the host is \${ACR}.azurecr.io)}"
TAG="${TAG:-latest}"

command -v az >/dev/null 2>&1 || {
  echo "az CLI is required to build in Azure Container Registry" >&2
  exit 1
}

az acr build \
  --registry "$ACR" \
  --image "warble/starling-lite:${TAG}" \
  --file "$ROOT/deploy/agentgateway/Dockerfile.starling-lite" \
  "$ROOT"
