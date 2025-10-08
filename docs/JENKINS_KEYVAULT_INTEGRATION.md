---
# Jenkins + Azure Key Vault integration (example)

This document provides a minimal example of how Jenkins running in AKS can retrieve secrets from Azure Key Vault using the Secrets Store CSI driver.

Prerequisites

- Key Vault created and secrets stored (see `scripts/setup-keyvault.ps1`).
- AKS cluster with a managed identity and a Key Vault access policy granting `get`/`list` to the cluster identity.
- Install the Secrets Store CSI driver and Azure Key Vault provider (see provider docs).

Example SecretProviderClass (Kubernetes YAML)

```yaml
apiVersion: secrets-store.csi.x-k8s.io/v1
kind: SecretProviderClass
metadata:
  name: azure-kv-csi
spec:
  provider: azure
  secretObjects:
    - secretName: jenkins-admin-password
      type: Opaque
      data:
        - objectName: vm-admin-password
          key: password
  parameters:
    usePodIdentity: "false"
    useVMManagedIdentity: "true"         # set to true for AKS managed identity
    userAssignedIdentityID: ""          # optional: provide if using user-assigned identity
    keyvaultName: "<your-kv-name>"
    objects:  |
      array:
        - |
          objectName: vm-admin-password
          objectType: secret
    tenantId: "<tenant-id>"
```

Example Jenkins agent container snippet

```yaml
volumeMounts:
- name: secrets-store-inline
  mountPath: /mnt/secrets
  readOnly: true

volumes:
- name: secrets-store-inline
  csi:
    driver: secrets-store.csi.k8s.io
    readOnly: true
    volumeAttributes:
      secretProviderClass: "azure-kv-csi"
```

How it works

- The CSI driver maps the Key Vault secret into a volume mounted by the Pod.
- The `secretObjects` block optionally syncs the secret into a Kubernetes Secret which Jenkins can consume as a credentials entry.

Jenkins usage

- Mount the secret via a Kubernetes Secret (see `secretObjects`) and configure Jenkins credentials to read that secret as a username/password or secret text.

Security notes

- Grant least privilege to Key Vault access policies. Prefer pod-managed identities (workload identity) when possible.
- Rotate Jenkins admin password regularly and store audit logs.
---
