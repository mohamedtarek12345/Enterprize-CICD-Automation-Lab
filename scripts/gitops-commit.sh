#!/usr/bin/env bash
# gitops-commit.sh
# Helper script to create a HelmRelease file and commit it to a GitOps repository.
# Usage: gitops-commit.sh <git_repo_url> <git_branch> <acr_name> <image_name> <image_tag>

set -euo pipefail

if [ "$#" -ne 5 ]; then
  echo "Usage: $0 <git_repo_url> <git_branch> <acr_name> <image_name> <image_tag>"
  exit 2
fi

GIT_REPO="$1"
GIT_BRANCH="$2"
ACR_NAME="$3"
IMAGE_NAME="$4"
IMAGE_TAG="$5"

TMPDIR=$(mktemp -d)
cleanup() { rm -rf "$TMPDIR"; }
trap cleanup EXIT

echo "Cloning ${GIT_REPO}@${GIT_BRANCH} into ${TMPDIR}"
git clone --branch "$GIT_BRANCH" "$GIT_REPO" "$TMPDIR"
cd "$TMPDIR"

TARGET_DIR="gitops/clusters/cicd/apps/${IMAGE_NAME}"
mkdir -p "$TARGET_DIR"

cat > "${TARGET_DIR}/helmrelease.yaml" <<YAML
apiVersion: helm.toolkit.fluxcd.io/v2
kind: HelmRelease
metadata:
  name: ${IMAGE_NAME}
  namespace: default
  labels:
    app.kubernetes.io/name: ${IMAGE_NAME}
    app.kubernetes.io/managed-by: flux
spec:
  interval: 5m
  timeout: 5m
  chart:
    spec:
      chart: ${IMAGE_NAME}
      sourceRef:
        kind: HelmRepository
        name: acr-helm-repo
        namespace: flux-system
      interval: 5m
  install:
    remediation:
      retries: 3
  upgrade:
    remediation:
      retries: 3
      remediateLastFailure: true
    cleanupOnFail: true
  rollback:
    cleanupOnFail: true
  values:
    image:
      repository: ${ACR_NAME}.azurecr.io/${IMAGE_NAME}
      tag: ${IMAGE_TAG}
    replicaCount: 2
YAML

git add "${TARGET_DIR}/helmrelease.yaml"
if git diff --staged --quiet; then
  echo "No changes to commit"
else
  git commit -m "Release ${IMAGE_NAME}:${IMAGE_TAG}"
  git push origin "$GIT_BRANCH"
  echo "Committed and pushed HelmRelease for ${IMAGE_NAME}:${IMAGE_TAG}"
fi

exit 0
