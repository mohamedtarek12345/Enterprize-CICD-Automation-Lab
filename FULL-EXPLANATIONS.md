# Full explanations: every script line and argument

This is a deep-dive reference to complement the concise top-level `README.md`. If you are starting the lab, read `README.md` first.

This file expands each script and command used in the lab. It is intentionally verbose to serve as a detailed instruction manual and reference.

---

## **Table of contents**

- provision-azure.ps1
- install-jenkins.sh
- install-flux.sh
- scan-trivy.sh
- install-prometheus.sh
- Jenkinsfile (CI pipeline)
- Helm chart deep dive (values and templates)
- Flux sources and Kustomization rationale
- Terraform modules and variables overview
- Secrets Store CSI + Azure Key Vault usage
- Kyverno signed-images policy
- ACR Helm OCI push and authentication
- Sample app (ports, probes) rationale
- Troubleshooting

---

## **provision-azure.ps1**

PowerShell script to provision Azure resources for the lab. It uses the Azure CLI (`az`) to create a resource group, Azure Container Registry (ACR), Azure Kubernetes Service (AKS) cluster, and optional VMs.

### **Parameters**

**Typical parameters used by the provisioning script:**

- `SubscriptionId` (string, optional): Azure subscription id to target. If provided the script will set the active subscription to this value to avoid creating resources in an unexpected subscription.
- `Location` (string, default: `eastus`): Azure region. Change to a region with available AKS capacity if needed.
- `ResourceGroup` (string, default: `cicd-lab-rg`): Resource group name to store lab resources.
- `AcrName` (string, default: `cicdlabacr`): Name for Azure Container Registry (must be globally unique).
- `AksName` (string, default: `cicd-lab-aks`): Name for the AKS cluster.
- `AksNodeCount` (int, default: `3`): Number of worker nodes for AKS.
- `VmAdminUser` / `VmAdminPassword`: Credentials for lab VMs (prefer `SecureString` and Key Vault for production).
- `SshPublicKeyPath`: SSH public key path for Linux VM admin (generate with `ssh-keygen -t rsa -b 4096` if you don't have one).

**Important command descriptions and examples:**

```powershell
az account set --subscription <id>
```

Sets the active subscription for the Azure CLI. Without this, `az` uses the default subscription in your account which might create resources in the wrong subscription.

```powershell
az group create --name $ResourceGroup --location $Location
```

Creates a resource group. The resource group is the primary unit of management for Azure resources; deleting the group deletes its contained resources.

```powershell
az acr create --resource-group $ResourceGroup --name $AcrName --sku Standard --admin-enabled false
```

- `--sku Standard`: mid-tier features and reasonable price. `Basic` is cheaper but limited; `Premium` enables advanced network features.
- `--admin-enabled false`: disables ACR admin user and encourages using Azure AD authentication via managed identities.

```powershell
az aks create --resource-group $ResourceGroup --name $AksName --node-count $AksNodeCount \
  --enable-managed-identity --generate-ssh-keys --attach-acr $AcrName --enable-addons monitoring --kubernetes-version 1.24.0
```

- `--enable-managed-identity`: creates a managed identity for AKS (preferred for security/rotation).
- `--generate-ssh-keys`: generate SSH keys for node access when needed.
- `--attach-acr $AcrName`: allows AKS to pull images from ACR via Azure AD role assignment.
- `--enable-addons monitoring`: enables Azure Monitor for containers for logs/metrics.

```powershell
az aks get-credentials --resource-group $ResourceGroup --name $AksName --overwrite-existing
```

Fetches kubeconfig and merges it into the default kubeconfig. `--overwrite-existing` updates the context for the lab.

```powershell
az vm create --resource-group $ResourceGroup --name $RhelVmName --image RHEL --admin-username $VmAdminUser \
  --ssh-key-values $SshPublicKeyPath --size Standard_D2s_v3
```

Creates a RHEL VM with SSH public key authentication. Choose VM size appropriate for tests; `Standard_D2s_v3` is a good general-purpose example.

```powershell
az vm create --resource-group $ResourceGroup --name $WinVmName --image Win2019Datacenter --admin-username $VmAdminUser \
  --admin-password <secure> --size Standard_D2s_v3
```

Creates a Windows Server VM. For production, store credentials in Key Vault.

---

## install-jenkins.sh

Common shell flags at the top of install scripts:

```sh
set -euo pipefail
```

- `set -e`: exit on any command with non-zero status.
- `set -u`: error on unset variables.
- `set -o pipefail`: ensure failures inside pipes are detected.

Example variables for a Jenkins Helm install:

```sh
NAMESPACE="jenkins"
RELEASE_NAME="jenkins"
PVC_SIZE="20Gi"
JENKINS_ADMIN_PASSWORD_SECRET="jenkins-admin-password"
```

```sh
kubectl create namespace $NAMESPACE || true
helm repo add jenkins https://charts.jenkins.io
```

- `kubectl create namespace $NAMESPACE || true`: creates the namespace if missing; `|| true` ignores an error if it already exists.
- `helm repo add jenkins`: adds the official Jenkins Helm chart repository.

Example Helm upgrade/install (demo password generation shown; use Key Vault in production):

```sh
helm upgrade --install $RELEASE_NAME jenkins/jenkins --namespace $NAMESPACE \
  --set controller.persistentVolumeClaim.storageClass=default \
  --set controller.persistentVolumeClaim.size=$PVC_SIZE \
  --set controller.adminPassword=$(echo "$(date +%s)" | sha256sum | head -c 32) \
  --set controller.jenkinsUrl=jenkins.example.local --wait
```

- `--wait`: waits for Kubernetes resources to become ready.

```sh
kubectl create secret generic $JENKINS_ADMIN_PASSWORD_SECRET --namespace $NAMESPACE --from-literal=password="<jenkins-admin-password>" || true
```

Creates a fallback secret; replace with Key Vault integration for production secrets.

---

## install-flux.sh

Set `GIT_URL` and `GIT_BRANCH` to the GitOps repository you control. Flux needs read access to the repo (HTTPS or SSH).

```sh
flux install --export > flux-install.yaml || true
kubectl apply -f flux-install.yaml
```

- `flux install`: bootstraps Flux CRDs and controllers. Using `--export` produces YAML suitable for checking into source control.
- GitRepository and Kustomization resources declare the source repo and the path Flux will sync. `prune: true` removes resources no longer present in Git.

---

## scan-trivy.sh

Example usage and behavior:

```sh
IMAGE="$1"
TRIVY_OUTPUT="trivy-output.json"
SEVERITY_THRESHOLD="CRITICAL"

trivy image --severity HIGH,CRITICAL --format table $IMAGE
```

- Scans HIGH and CRITICAL severities to reduce noise.

```sh
trivy image --quiet --format json --output $TRIVY_OUTPUT $IMAGE
```

- JSON output is easy to parse with `jq`.

```sh
CRITICAL_COUNT=$(jq '[.Results[].Vulnerabilities[]? | select(.Severity=="CRITICAL")] | length' $TRIVY_OUTPUT)
if [ "$CRITICAL_COUNT" -gt 0 ]; then
  exit 3
fi
```

- The `jq` expression filters vulnerabilities by severity and counts them; the script fails if any `CRITICAL` are found.

---

## install-prometheus.sh

Example Prometheus + Grafana install:

```sh
NAMESPACE="monitoring"
RELEASE_NAME="prom-stack"

kubectl create namespace $NAMESPACE || true
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm upgrade --install $RELEASE_NAME prometheus-community/kube-prometheus-stack \
  --namespace $NAMESPACE --set grafana.persistence.enabled=true \
  --set grafana.adminPassword="<grafana-admin-password>" --wait
```

- `kube-prometheus-stack` bundles Prometheus Operator and Grafana with sensible defaults.
- `grafana.persistence.enabled=true` persists Grafana dashboards and users.

---

## Jenkinsfile (CI pipeline notes)

- Environment variables: keep common values like `ACR_NAME` and `IMAGE_TAG` in env blocks.
- Build: `docker build -t <acr>/app:tag .` builds and tags the image for pushing to ACR.
- Trivy scan: run `./scripts/scan-trivy.sh` and fail early on critical vulnerabilities.
- Push image: use `az acr login` then `docker push` to ACR (uses the current `az` session).
- Package Helm: `helm package <chart> --destination packaged` then push with OCI support:

```sh
helm push packaged/<chart>.tgz oci://<acr>.azurecr.io/helm
```

- Requires Helm 3.8+ for OCI push support.
- GitOps commit: Jenkins can update the GitOps repo with a new HelmRelease or Kustomize patch so Flux reconciles the change.

---

## Helm chart deep dive (values and templates)

### Values

- `image.repository` / `image.tag`: Set by CI to point to ACR and the build tag.
- `containerPort`: Default 3000. Used by Deployment container `ports` and probes.
- `service.port` / `service.targetPort`: Service exposure. `targetPort` defaults to `containerPort`.
- `ingress.enabled`, `ingress.className`, `ingress.hosts`, `ingress.tls`: Optional external exposure.

### Templates

- `templates/deployment.yaml`:
  - Uses `{{ .Values.containerPort }}` for `containerPort` and probes paths `/healthz` and `/ready`.
  - Labels use helpers from `_helpers.tpl` for consistency.
- `templates/service.yaml`:
  - Exposes `service.port` and forwards to `service.targetPort` (or `containerPort`).
- `templates/ingress.yaml` (optional):
  - Renders only when `ingress.enabled=true`.
  - Hosts and paths driven by `ingress.hosts` array.
- `templates/_helpers.tpl`:
  - Defines `sample-app.name`, `sample-app.fullname`, and common labels.

---

## Flux sources and Kustomization rationale

- `gitops/clusters/cicd/flux-system/sources.yaml`:
  - `GitRepository` named `enterprize-lab` points Flux to the repo/branch.
  - `HelmRepository` named `acr-helm-repo` with `type: oci` for ACR Helm charts.
- `gitops/clusters/cicd/kustomization.yaml` (kustomize file):
  - Includes `flux-system/sources.yaml` and other cluster resources in this path.
- `gitops/clusters/cicd/kustomization-cr.yaml` (Flux Kustomization CR):
  - Tells Flux to reconcile path `./gitops/clusters/cicd` from `enterprize-lab` every 5m.
  - `prune: true`, `wait: true`, `timeout: 3m` for safer rollouts.

---

## Terraform modules and variables overview

- Root under `scripts/terraform/` with example `terraform.tfvars.example`:
  - Core vars: `resource_group_name`, `location`, `acr_name`, `aks_name`, `node_count`, VM names and sizes.
  - Optional networking: provide existing VNet/Subnet IDs if reusing infra.
  - Optional Key Vault: names to integrate with Secrets Store CSI.
- Modules:
  - `modules/aks`: AKS cluster (managed identity, ACR attachment recommended).
  - `modules/acr_kv`: Example integration between ACR and Key Vault if needed.
  - `modules/network`: VNet/subnets for AKS/VMs.
  - `modules/vm`: Safe-by-default VM examples (Linux/Windows) for hybrid scenarios.
- Backends:
  - Configure `backend.tf` with Azure storage; run `create-tf-backend.ps1` once to provision.

---

## Secrets Store CSI + Azure Key Vault usage

- Install driver/provider per `docs/secrets-store-csi/secrets-store-csi-install.md`.
- Use a `SecretProviderClass` referencing Key Vault objects; mount into pods via CSI volume.
- For Jenkins, prefer injecting credentials via CSI + projected secrets or using workload identity.
- Ensure proper RBAC and Key Vault access policies/Role Assignments for the identity used by the workload.

---

## Kyverno signed-images policy

- Policy examples under `policies/kyverno/` require cosign signatures.
- Roll out after image signing works in CI (to avoid blocking initial deployments).
- Tune exceptions/namespaces while bootstrapping.

---

## ACR Helm OCI push and authentication

- Requires Helm 3.8+ for OCI support: `helm registry login <acr>.azurecr.io`.
- Jenkins example uses Azure CLI to fetch an ACR access token:
  - `az acr login --name <acr> --expose-token --query accessToken -o tsv`
  - `helm registry login <acr>.azurecr.io -u 00000000-0000-0000-0000-000000000000 -p <token>`
- Push charts with: `helm push packaged/<name>-<version>.tgz oci://<acr>.azurecr.io/helm`

---

## Sample app (ports, probes) rationale

- App listens on `PORT` or defaults to 3000 to avoid privileged ports.
- `/healthz` and `/ready` endpoints for liveness/readiness.
- Helm chart now aligns `containerPort`, Service `targetPort`, and probes to 3000 by default.

---

## Troubleshooting

- Docker not available on build agent:
  - Ensure Docker-in-Docker or host Docker is available, or switch build strategy to Kaniko/Buildx with remote builder.
- Helm OCI push fails:
  - Verify Helm >= 3.8; ensure `helm registry login` succeeds with ACR token.
- Flux not reconciling:
  - Check `flux get kustomizations -n flux-system`; verify `GitRepository` status and path.
- Probes failing:
  - Confirm Service `targetPort` matches `containerPort`; ensure app logs indicate correct listening port.

---

## Security & best practices

- Replace inline passwords with Key Vault-managed secrets and use pod identities or narrowly-scoped service principals.
- Use private endpoints for ACR and Key Vault where possible.
- Enforce admission policies (Kyverno / OPA / Gatekeeper) and PodSecurity admission in AKS.

---

## Verification guidance

- Run `az login` and set the target subscription before provisioning.
- Validate Terraform with `terraform init` and `terraform plan` after filling variables and backend configuration.
- To test scripts without creating cloud resources, run non-destructive checks such as `az account show` and `kubectl version --client`.

---
