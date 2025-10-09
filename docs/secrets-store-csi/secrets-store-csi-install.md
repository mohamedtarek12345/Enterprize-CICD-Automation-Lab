# Secrets Store CSI driver + Azure Key Vault (example)

This folder contains guidance and example manifests to mount Azure Key Vault secrets into pods using the Secrets Store CSI driver and the Azure Key Vault provider.

---

## 1. Install the Secrets Store CSI driver and Azure provider (cluster-admin required). Use Helm or manifests from the official repo

---

## 2. Example SecretProviderClass (replace values)

```yaml
apiVersion: secrets-store.csi.x-k8s.io/v1
kind: SecretProviderClass
metadata:
  name: azure-keyvault-spc
spec:
  provider: azure
  secretObjects:                                   # optional: copy to k8s secret
  - secretName: jenkins-admin
    type: Opaque
    data:
    - objectName: jenkins-admin-password
      key: password
  parameters:
    usePodIdentity: "false"                        # set to true if using aad-pod-identity
    useVMManagedIdentity: "false"                  # set true when using VM/MSI-based identity
    clientID: "<client-id-if-using-service-principal>"
    keyvaultName: "<your-keyvault-name>"
    objects:  |
      array:
        - |
          objectName: jenkins-admin-password
          objectType: secret
    tenantId: "<tenant-id>"
```

---

## 3. Example pod that mounts the secret as a file and also gets a k8s secret copy for Jenkins

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: jenkins-agent-secret-demo
spec:
  containers:
  - name: app
    image: busybox
    command: ["/bin/sh","-c","sleep 3600"]
    volumeMounts:
    - name: secrets-store-inline
      mountPath: "/mnt/secrets"
      readOnly: true
  volumes:
  - name: secrets-store-inline
    csi:
      driver: secrets-store.csi.k8s.io
      readOnly: true
      volumeAttributes:
        secretProviderClass: "azure-keyvault-spc"
```

---

## Notes

- Use managed identities or service principals with least privilege to access Key Vault.

- The SecretProviderClass can be configured to also create a Kubernetes Secret (shown) so applications that expect k8s Secrets can use them.

- For production, consider using `useVMManagedIdentity: "true"` with a VM or pod identity for better security.
  
---
