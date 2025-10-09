# Cosign signing and verification guidance

This document explains practical approaches to sign container images with `cosign` in CI and how to verify signatures in-cluster or via delivery tools.

---

## 1. Sign images in CI

- Use cosign on the Jenkins agent to sign an image after pushing to ACR. Example:

```bash
# sign with a key file available to the agent (see scripts/cosign-upload-key.sh to store a key in Key Vault)
cosign sign --key cosign.key ${ACR_NAME}.azurecr.io/${IMAGE_NAME}:${IMAGE_TAG}
```

- Store signing keys securely. Options:
  - Upload private key material to Azure Key Vault as a secret (less preferred unless HSM-backed) and mount via Secrets Store CSI.
  - Use dedicated HSM/key management and integrate cosign with Key Vault/Key Protection when supported.

---

## 2. Lightweight enforcement with Kyverno

- Kyverno policy example: see `policies/kyverno/require-signed-images.yaml` for a ready-to-use example and guidance.
- This policy requires pods to have the annotation `image.sig/cosign: "true"` to indicate signed images.

---

## 3. Flux / admission-time verification (stronger)

- Use Flux image policies or an admission controller that performs an actual cosign signature verification against a trusted public key stored in Key Vault or a secure repo.
- Using a webhook or policy controller enables cryptographic verification rather than relying solely on annotations.

---

## Notes

- This repository includes guidance only. Implementation requires creating signing keys and configuring the build agent with access to the signing key. For stronger security, use a hardware-backed key (HSM) and short-lived credentials.

---
