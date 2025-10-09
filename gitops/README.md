# GitOps (Flux) Quick Guide

## Structure

- `clusters/cicd/` — Cluster manifests applied by Flux
  - `flux-system/sources.yaml` — GitRepository and HelmRepository (OCI ACR) sources
  - `kustomization.yaml` — Base Kustomize configuration including sources and Flux CRD
  - `kustomization-cr.yaml` — Flux Kustomization CRD for cluster reconciliation
  - `apps/sample-app/` — Target location for HelmRelease written by CI pipeline

---

## Usage

1. **Bootstrap Flux**: Use `scripts/install-flux.sh` to bootstrap Flux on your cluster
2. **Configure Sources**: Flux will watch the GitRepository defined in `flux-system/sources.yaml`
3. **CI/CD Integration**: Jenkins pipeline publishes Helm charts to ACR and commits `apps/sample-app/helmrelease.yaml` with new image tags
4. **Automatic Reconciliation**: Flux detects changes and deploys updates automatically

---

## Best Practices

- **Branch Protection**: Protect the main branch and enable signed commits for production
- **Multi-Environment**: Create separate directories (`clusters/dev`, `clusters/stage`, `clusters/prod`) with environment-specific Kustomizations
- **Health Checks**: Monitor Flux Kustomization status with `flux get kustomizations`
- **Alerts**: Configure Flux alerts for reconciliation failures
- **Secrets Management**: Use Sealed Secrets or Azure Key Vault with Secrets Store CSI

---

## Key Features

- ✅ **Prune enabled**: Removes resources deleted from Git
- ✅ **Wait enabled**: Ensures resources are ready before proceeding
- ✅ **Retry logic**: Automatic retries on failures with configurable intervals
- ✅ **Health checks**: Built-in health assessment for deployed resources
- ✅ **OCI support**: Helm charts stored in Azure Container Registry

---
