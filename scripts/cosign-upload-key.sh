#!/usr/bin/env bash
# Example: upload a cosign key to Azure Key Vault as a secret
# Usage: ./cosign-upload-key.sh <key-file> <keyvault-name> <secret-name>

set -euo pipefail

KEYFILE="$1"
KVNAME="$2"
SECRETNAME="$3"

if [ ! -f "$KEYFILE" ]; then
  echo "Key file not found: $KEYFILE"
  exit 2
fi

az keyvault secret set --vault-name "$KVNAME" --name "$SECRETNAME" --file "$KEYFILE"
echo "Uploaded $KEYFILE to Key Vault $KVNAME as secret $SECRETNAME"
