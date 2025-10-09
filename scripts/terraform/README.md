# Terraform Infrastructure Provisioning

This directory contains Terraform configurations for provisioning Azure infrastructure for the CI/CD lab.

## Overview

The Terraform setup provisions:

- Azure Container Registry (ACR)
- Azure Kubernetes Service (AKS) cluster
- Optional: Virtual Machines for testing
- Optional: Networking resources (VNet, Subnets)
- Optional: Azure Key Vault integration

## Quick Start

### 1. Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.0
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli) installed and authenticated
- Azure subscription with contributor access

### 2. Setup Backend (One-time)

Create a storage account for Terraform state:

```powershell
pwsh ./create-tf-backend.ps1
```

This creates:

- Resource group for Terraform state
- Storage account
- Blob container for state files

### 3. Configure Variables

Copy and edit the example variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl

resource_group_name = "cicd-lab-rg"
location           = "eastus"
acr_name           = "cicdlabacr"  # Must be globally unique
aks_name           = "cicd-lab-aks"
node_count         = 3
```

### 4. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply
```

## Modules

### `modules/aks/`

- Provisions AKS cluster with managed identity
- Attaches to ACR for image pulling
- Optional: Azure Monitor integration

### `modules/acr_kv/`

- Azure Container Registry setup
- Optional Key Vault integration
- Service principal/managed identity configuration

### `modules/network/`

- VNet and subnet creation
- Optional: Private endpoints for ACR/AKS

### `modules/vm/`

- Linux/Windows VM provisioning
- Used for Jenkins agents or testing

## File Structure

```text
terraform/
├── main.tf                    # Main configuration
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output values
├── terraform.tfvars.example   # Example variables
├── create-tf-backend.ps1      # Backend setup script
├── modules/                   # Reusable modules
│   ├── aks/
│   ├── acr_kv/
│   ├── network/
│   └── vm/
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

Or use the cleanup script:

```powershell
pwsh ../cleanup-azure.ps1
```

## Security Best Practices

- **Never commit** `terraform.tfvars` with sensitive values
- Use Azure Key Vault for secrets
- Enable managed identities instead of service principals where possible
- Configure private endpoints for production environments
- Review security findings with `tfsec` and `checkov`

## Validation

Run security scans before applying:

```bash
# TFSec scan
tfsec .

# Checkov scan
checkov -d .

# TFLint
tflint
```

## Troubleshooting

### State Lock Issues
If Terraform state is locked, identify and release the lock via Azure Portal (Storage Account → Blob container → state file properties).

### Provider Version Conflicts
Ensure you're using compatible provider versions specified in `versions.tf`.

### ACR Name Already Exists
ACR names must be globally unique across Azure. Choose a different name in `terraform.tfvars`.

## Additional Resources

- [Terraform Azure Provider Docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [AKS Terraform Examples](https://github.com/terraform-providers/terraform-provider-azurerm/tree/main/examples/kubernetes)
- Module-specific READMEs: See each module directory for detailed documentation
