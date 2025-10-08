#!/usr/bin/env bash
# install-flux.sh
# Bootstraps Flux v2 into the current kubectl context and points it at the provided Git repo.

set -euo pipefail

# Preflight checks
if ! command -v flux >/dev/null 2>&1; then
  echo "ERROR: flux CLI is required but not found in PATH" >&2
  exit 2
fi
if ! command -v kubectl >/dev/null 2>&1; then
  echo "ERROR: kubectl is required but not found in PATH" >&2
  exit 2
fi

GIT_URL="${GIT_URL:-https://github.com/your-org/your-gitops-repo}"
GIT_BRANCH="${GIT_BRANCH:-main}"
KUSTOMIZATION_DIR="${KUSTOMIZATION_DIR:-clusters/cicd}"

if [ -z "$GIT_URL" ]; then
  echo "Set GIT_URL to the repository Flux will watch (env var)"
  exit 1
fi

echo "Installing Flux components"
flux install --export > flux-install.yaml || true
kubectl apply -f flux-install.yaml

echo "Creating/Updating GitRepository resource"
cat <<EOF | kubectl apply -f -
apiVersion: source.toolkit.fluxcd.io/v1beta2
kind: GitRepository
metadata:
  name: lab-repo
  namespace: flux-system
spec:
  interval: 1m
  url: $GIT_URL
  ref:
    branch: $GIT_BRANCH
EOF

echo "Creating/Updating Kustomization to sync manifests from $KUSTOMIZATION_DIR"
cat <<EOF | kubectl apply -f -
apiVersion: kustomize.toolkit.fluxcd.io/v1beta2
kind: Kustomization
metadata:
  name: cicd-cluster
  namespace: flux-system
spec:
  interval: 1m
  path: "./$KUSTOMIZATION_DIR"
  prune: true
  wait: true
  timeout: 2m
  sourceRef:
    kind: GitRepository
    name: lab-repo
EOF

echo "Flux bootstrapped. Flux will reconcile manifests from $GIT_URL:$GIT_BRANCH at $KUSTOMIZATION_DIR"