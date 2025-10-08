#!/usr/bin/env bash
set -euo pipefail

echo "Installing Secrets Store CSI driver (provider-azure)..."
# Add Helm repo and install driver and provider
helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
helm repo update

helm upgrade --install csi-secrets-store secrets-store-csi-driver/secrets-store-csi-driver \
  --namespace kube-system --create-namespace \
  --set syncSecret.enabled=true

echo "Install Azure provider (follow provider docs for latest manifests)"
# This downloads the provider manifests - recommend checking upstream for latest instructions.
kubectl apply -f https://raw.githubusercontent.com/Azure/secrets-store-csi-driver-provider-azure/main/deploy/aks/deployment.yaml

echo "Secrets Store CSI driver and provider applied."
