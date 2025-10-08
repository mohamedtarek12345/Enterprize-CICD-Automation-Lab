# GitOps (Flux) quick guide

## Structure

- `clusters/cicd/` — cluster manifests applied by Flux
  - `flux-system/sources.yaml` — GitRepository and HelmRepository (OCI ACR)
  - `kustomization.yaml` — includes sources and other resources
  - `apps/sample-app/` — target location for HelmRelease written by CI
  
---

## Usage

1. Create a new Git repo from this folder (or point Flux at this path in the same repo).
2. Bootstrap Flux to watch this repo and `clusters/cicd` path (see `scripts/install-flux.sh`).
3. CI (Jenkins) publishes Helm charts to ACR and commits `apps/sample-app/helmrelease.yaml` with the new image tag.

---

## Notes

- Protect the main branch; enable signed commits for production.
- For multiple environments, create `clusters/dev`, `clusters/stage`, `clusters/prod` with separate Kustomizations.

---
