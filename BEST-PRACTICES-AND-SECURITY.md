# Best Practices and Security Considerations

This document summarizes good practices already present in the repo and concrete security/operability improvements to consider. It is organized by area (App, Containers, Helm/Kubernetes, CI/CD, GitOps, Terraform/Azure, Secrets, Policy).

---

## What’s already good

- Application
  - Uses a non-privileged default port (3000) to avoid root binding.
  - Exposes health/readiness endpoints (`/healthz`, `/ready`) for safe rollouts and probes.
  - Cross-platform smoke tests (Windows-friendly) in Node.
- Container
  - Minimal `node:18-alpine` base image with `npm ci --only=production`.
  - Explicit `EXPOSE 3000` and simple `CMD`.
- Helm/Kubernetes
  - Consistent port alignment across Deployment, Service, and probes.
  - Probes configured with sane initial delays/periods.
  - Ingress template optional and off by default.
  - Template helpers (`_helpers.tpl`) for stable names/labels.
- CI/CD
  - Jenkins pipeline split into clear stages (build, scan, push, package, GitOps commit).
  - Trivy integrated for vulnerability scanning.
  - Helm OCI push to ACR with explicit login flow.
  - Chart version/appVersion tied to build tag for traceability.
- GitOps/Flux
  - `GitRepository` + `Kustomization` with `prune: true` and `wait: true`.
  - Sources declared for OCI Helm repo in ACR.
- Terraform/Azure
  - Provider constraints and separate example `terraform.tfvars.example` with guidance.
  - Backend template provided, promoting remote state.
- Secrets & Policy
  - Documentation for Secrets Store CSI + Key Vault.
  - Kyverno example for requiring signed images (cosign) present.

---

## Improvements to consider (actionable)

- Application
  - Add structured logging (JSON) and request logging with privacy filters.
  - Add graceful shutdown (SIGTERM handler) for zero-downtime updates.
- Container
  - Pin base images to digest to reduce supply-chain drift (e.g., `node:18-alpine@sha256:...`).
  - Add non-root user in the image and drop privileges by default.
- Helm/Kubernetes
  - Add `securityContext` on Pod/Container:
    - `runAsNonRoot: true`, `runAsUser: 10001`, `runAsGroup: 10001`
    - `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`
    - Drop Linux capabilities (`capabilities: drop: ["ALL"]`)
  - Set resource `requests` and `limits` (CPU/Memory) in `values.yaml`.
  - Add `podDisruptionBudget` and `horizontalPodAutoscaler` (optional) for resilience.
  - Consider `NetworkPolicy` to restrict ingress/egress to only what’s needed.
  - Configure `ServiceAccount` with least-privilege RBAC if the app needs API access.
  - Ingress TLS: document/enable certificate management (e.g., cert-manager) for HTTPS.
- CI/CD (Jenkins)
  - Use a managed identity or narrowly scoped service principal for ACR auth; avoid user-context `az login` on agents.
  - Consider building with Kaniko/BuildKit on Kubernetes to avoid Docker-in-Docker risks.
  - Fail the pipeline on Trivy HIGH/CRITICAL with baselines/exceptions tracked in code.
  - Add SAST/semgrep and dependency checks; enable `npm audit` in CI with severity gates.
  - Sign images with cosign (keys in Key Vault or keyless OIDC) and publish attestations (SLSA provenance).
  - Protect Jenkins credentials via Kubernetes secrets + Secrets Store CSI backed by Key Vault.
- Git & Repo Hygiene
  - Enable branch protection rules, required status checks, and signed commits for protected branches.
  - Use CODEOWNERS and PR templates; add `CONTRIBUTING.md` and `LICENSE` if open-sourcing.
  - Add Dependabot/Renovate for image and dependency updates.
- GitOps/Flux
  - Add health checks and alerts for `Kustomization` failures.
  - Split environments (`clusters/dev|stage|prod`) with promotion workflow.
  - Store Helm `values` overlays per environment; avoid editing base chart directly.
- Terraform/Azure
  - Enforce remote backend with state locking; do not commit state files.
  - Prefer Private Endpoints for ACR and Key Vault; restrict public network access.
  - Use Key Vault to inject Terraform sensitive variables (or environment secrets).
  - Tag all Azure resources consistently (owner, env, cost-center).
  - Consider Azure Policy to enforce allowed SKUs/locations and private endpoints.
- Secrets & Identity
  - Use Workload Identity (or Managed Identity) for pods to reach Key Vault/ACR without secrets.
  - Rotate credentials periodically; avoid long-lived tokens.
- Policy
  - Expand Kyverno policies: disallow privileged pods, require `securityContext`, enforce image registry, deny `:latest` tags in prod.
  - Admission control for resource quotas/namespaces; Pod Security Admission set to baseline/restricted.

---

## Quick snippets (examples)

- Example container security context (values.yaml):

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
  runAsGroup: 10001
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities:
    drop: ["ALL"]
```

- Example resource requests/limits:

```yaml
resources:
  requests:
    cpu: 50m
    memory: 64Mi
  limits:
    cpu: 200m
    memory: 256Mi
```

- Example NetworkPolicy (ingress-only from namespace):

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: sample-app-deny-all-except-namespace
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              name: default
  egress:
    - to:
        - namespaceSelector: {}
```

---

## Audit status

- No obvious secrets or credentials committed.
- Liveness/readiness probes consistent and working.
- Charts render cleanly; ports standardized to 3000.
- OCI Helm push configured; Trivy scanning present.
- Items to address next for defense-in-depth: securityContext, resources, NetworkPolicy, identity for Jenkins/pods, TLS on ingress, policies enforcing non-root and signed images.

---
