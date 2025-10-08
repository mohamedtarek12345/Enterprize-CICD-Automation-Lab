# LAB Guide: Run the lab end-to-end

This guide walks you through the minimum steps to run the lab. You don’t need to know everything about Kubernetes or Terraform to get started.

## 1) Prerequisites

- Windows 10/11 with PowerShell 7 (or Linux/macOS terminal)
- Tools: Azure CLI, kubectl, helm, git, Node.js 18+
- Optional: Docker Desktop (for local container runs), Terraform

## 2) Run the sample app locally (fastest feedback)

```powershell
cd sample-app
npm ci
npm start
# In another terminal:
curl http://127.0.0.1:3000/healthz
```

## 3) Render the Helm chart (see what will be deployed)

```powershell
helm template sample-app ./helm-chart
```

## 4) Bootstrap Flux against your Git repo

```powershell
$env:GIT_URL = "https://github.com/your-org/your-gitops-repo"
$env:GIT_BRANCH = "main"
pwsh -File .\scripts\install-flux.sh
```

## 5) Jenkins pipeline (high level)

- Jenkinsfile builds the image, runs Trivy, pushes to ACR, packages Helm, and commits GitOps changes.
- Ensure your Jenkins agent has: docker, az, helm, trivy.
- Configure ACR access (Managed Identity or SP) as per `jenkins/Jenkinsfile` comments.

## 6) What to learn next

- Terraform: `scripts/terraform/README.md`
- Policies and signing: `docs/COSIGN_POLICY.md`, `policies/kyverno/*`
- Secrets with Key Vault: `docs/secrets-store-csi/secrets-store-csi-install.md`

If anything fails, check `FULL-EXPLANATIONS.md` for deep-dive troubleshooting.

---
