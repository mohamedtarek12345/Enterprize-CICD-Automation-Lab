#!/usr/bin/env bash
# Simple smoke test skeleton for the VM module — non-destructive, informational only.
# This script assumes you have Azure CLI authenticated and the VM module applied (vm_count > 0).

if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  echo "Usage: $0 <resource-group> <vm-name-prefix>"
  echo "Example: $0 cicd-lab-rg cicd-lab-vm"
  exit 0
fi

RG=${1:-}
PREFIX=${2:-}

if [ -z "$RG" ] || [ -z "$PREFIX" ]; then
  echo "Provide <resource-group> and <vm-name-prefix>. Use --help for details."
  exit 2
fi

echo "This is a non-destructive smoke test skeleton. Implement checks appropriate for your environment."
echo "Example: az vm list -g $RG --query '[].{name:name,os:storageProfile.osDisk.osType}' -o table"

exit 0
