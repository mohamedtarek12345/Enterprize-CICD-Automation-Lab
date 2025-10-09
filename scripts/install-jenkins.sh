#!/usr/bin/env bash
# install-jenkins.sh
# Installs Jenkins on the current kube-context (expects AKS kubectl context configured)

set -euo pipefail

# Preflight checks for required CLIs
if ! command -v helm >/dev/null 2>&1; then
  echo "ERROR: helm is required but not found in PATH" >&2
  exit 2
fi
if ! command -v kubectl >/dev/null 2>&1; then
  echo "ERROR: kubectl is required but not found in PATH" >&2
  exit 2
fi

NAMESPACE="jenkins"
RELEASE_NAME="jenkins"
PVC_SIZE="20Gi"
JENKINS_ADMIN_PASSWORD_SECRET="jenkins-admin-password" # For production use Key Vault

echo "Creating namespace $NAMESPACE"
kubectl create namespace $NAMESPACE || true

echo "Adding Jenkins Helm repo"
helm repo add jenkins https://charts.jenkins.io
helm repo update

echo "Installing Jenkins via Helm (stable chart)"
# Note: in production use a pre-created secret in Key Vault and integrate Jenkins with a Managed Identity.
helm upgrade --install $RELEASE_NAME jenkins/jenkins \
  --namespace $NAMESPACE \
  --set controller.persistentVolumeClaim.storageClass=default \
  --set controller.persistentVolumeClaim.size=$PVC_SIZE \
  --set controller.adminPassword=$(echo "$(date +%s)" | sha256sum | head -c 32) \
  --set controller.jenkinsUrl=jenkins.example.local \
  --wait

# Create a Kubernetes secret with admin password. In production, retrieve this from Key Vault or CI secret store.
if [ -n "${JENKINS_ADMIN_PASSWORD:-}" ]; then
  kubectl create secret generic $JENKINS_ADMIN_PASSWORD_SECRET --namespace $NAMESPACE --from-literal=password="$JENKINS_ADMIN_PASSWORD" || true
else
  echo "INFO: No JENKINS_ADMIN_PASSWORD provided. The chart will generate a password; for production supply a secret (Key Vault) or set JENKINS_ADMIN_PASSWORD env var."
fi

echo "Jenkins installation complete. To access: create an ingress or port-forward the service in the jenkins namespace."