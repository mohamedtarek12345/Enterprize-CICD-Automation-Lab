# CI/CD Automation Lab — Jenkins + FluxCD on AKS

## Tools & Components

- **Azure CLI (`az`)**: Manages Azure resources and services
- **kubectl**: Kubernetes CLI for cluster management
- **Helm**: Package manager for Kubernetes applications
- **Terraform**: Infrastructure as Code for Azure provisioning (optional)
  - Modules: AKS, ACR/KeyVault, Networking, VM provisioning

## CI/CD & Security Tools

- **Jenkins**: Primary CI pipeline with Docker, Trivy, and Helm support
- **FluxCD**: GitOps deployment to AKS with automatic reconciliation
- **Trivy**: Container image scanning for vulnerabilities (fails on HIGH/CRITICAL)
- **Cosign**: Image signing and verification
- **Kyverno**: Policy enforcement for signed images

## Monitoring & Security

- **Prometheus/Grafana**: Cluster monitoring and metrics visualization
- **Azure Monitor**: Container insights and logging
- **Secrets Store CSI**: Azure Key Vault integration
- **Azure Container Registry (ACR)**: OCI artifact registry for images and Helm charts

## Build & Deployment

- **Docker**: Container builds and image management
- **Helm OCI**: OCI-based Helm chart storage in ACR
- **PowerShell 7**: Cross-platform automation scripts
- **Git**: Source control and GitOps repository management

## Links

- Extended explanations: `FULL-EXPLANATIONS.md`
- Jenkins + Key Vault: `docs/JENKINS_KEYVAULT_INTEGRATION.md`
- Secrets Store CSI (AKV): `docs/secrets-store-csi/secrets-store-csi-install.md`
- Docs index: `docs/INDEX.md`
- Beginner's guide: `BEGINNERS-GUIDE.md`
- CI workflow: `.github/workflows/security-ci.yml` (fails on HIGH/CRITICAL findings)
- Dependency updates: `.github/dependabot.yml`S

This repo is a self-contained lab for a production-style CI/CD workflow:

- Jenkins builds, scans (Trivy), signs (cosign), and publishes images and Helm charts to ACR
- FluxCD deploys to AKS using GitOps
- Optional: Key Vault via Secrets Store CSI, Prometheus/Grafana

## Quick start

### 1) Prereqs: Azure CLI, kubectl, helm, git, PowerShell 7; optional Terraform
### 2) Provision infra (optional): see `scripts/terraform/README.md`
### 3) Install Flux against your Git repo

```powershell
$env:GIT_URL = "https://github.com/your-org/your-gitops-repo"; $env:GIT_BRANCH = "main"; pwsh -File .\scripts\install-flux.sh
```

### 4) Jenkins: use `jenkins/Jenkinsfile`; ensure agents have `docker`, `az`, `trivy`, `helm`
### 5) Sample app: see `sample-app/README.md` (port 3000), Helm chart in `helm-chart/`

## Repository map

- `helm-chart/` — Helm chart for the sample app (Ingress optional)
- `jenkins/` — Jenkins pipeline and runbook
- `gitops/` — Flux sources and cluster kustomization
- `sample-app/` — Node.js app with cross-platform smoke test
- `scripts/` — Installer scripts (Flux, Jenkins, Prometheus) and Terraform skeleton
- `docs/` — Reference docs (cosign policy, secrets store CSI, etc.)
- `TOOLS.md` — Tooling and versions

## Security tips

- Prefer Managed Identity or SP over ACR admin user; store secrets in Key Vault
- Enforce policies (Kyverno) and signed images before production promotion
- Helm hardening enabled by default (securityContext, resources, NetworkPolicy)
- CI scanners fail on HIGH/CRITICAL by default (Trivy/Checkov/tfsec)

## Links

- Extended explanations: `README-FULL-EXPLANATIONS.md`
- Jenkins + Key Vault: `docs/JENKINS_KEYVAULT_INTEGRATION.md`
- Secrets Store CSI (AKV): `docs/secrets-store-csi/secrets-store-csi-install.md`
- Docs index: `docs/INDEX.md`
- Beginner’s guide: `BEGINNERS-GUIDE.md`
- CI workflow: `.github/workflows/security-ci.yml` (fails on HIGH/CRITICAL findings)
- Dependency updates: `.github/dependabot.yml`
