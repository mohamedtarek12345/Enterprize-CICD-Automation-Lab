# CI runbook and local testing steps

This runbook explains how the Jenkins pipeline (Jenkinsfile) flows and how to test the build locally.

---

## Pipeline stages recap

- Checkout
- Build (docker build)
- Trivy Scan (`./scripts/scan-trivy.sh`)
- Push Image (`az acr login`; `docker push`)
- Package Helm (`helm package` + `helm push` to ACR OCI)
- GitOps Commit (clone gitops repo -> write `helmrelease.yaml` -> commit)

---

## Local tests before integrating with Jenkins

1. Build image locally:

   `docker build -t cicdlabacr.azurecr.io/sample-app:local .`

2. Run Trivy locally (install trivy first):

   `./scripts/scan-trivy.sh cicdlabacr.azurecr.io/sample-app:local`

3. Push to ACR (login with az):

   `az acr login --name <ACR_NAME>`
   `docker push cicdlabacr.azurecr.io/sample-app:local`

4. Package Helm chart and test install locally to cluster:

   `helm upgrade --install sample-app ./helm-chart --namespace default --set image.repository=cicdlabacr.azurecr.io/sample-app,image.tag=local`

Security note: replace any hard-coded ACR names and secrets with Key Vault and managed identities before sharing or running at scale.

---
