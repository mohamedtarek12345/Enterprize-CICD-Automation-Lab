<#
Creates an Azure Storage Account and Blob Container for Terraform remote state.
This script is interactive and idempotent. It requires az cli and that you are logged in (az login).

Usage: .\create-tf-backend.ps1 -ResourceGroupName my-rg -StorageAccountName mystateacct -Location eastus
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$ResourceGroupName,
  [Parameter(Mandatory=$true)][string]$StorageAccountName,
  [string]$Location = 'eastus',
  [string]$ContainerName = 'tfstate'
)

Write-Host "Checking for Azure CLI..."
az --version > $null 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Error "Azure CLI (az) not found. Install it before running this script."
  exit 1
}

Write-Host "Ensure you're logged in to the correct subscription (az account show)"
az account show

$rg = az group show --name $ResourceGroupName --query name -o tsv 2>$null
if (-not $rg) {
  Write-Host "Creating resource group $ResourceGroupName in $Location..."
  az group create --name $ResourceGroupName --location $Location | Out-Null
} else {
  Write-Host "Resource group $ResourceGroupName already exists."
}

$sa = az storage account show --name $StorageAccountName --resource-group $ResourceGroupName --query name -o tsv 2>$null
if (-not $sa) {
  Write-Host "Creating storage account $StorageAccountName (Standard_LRS)..."
  az storage account create --name $StorageAccountName --resource-group $ResourceGroupName --location $Location --sku Standard_LRS --kind StorageV2 --encryption-services blob | Out-Null
} else {
  Write-Host "Storage account $StorageAccountName already exists."
}

# Get storage account key
$key = az storage account keys list --account-name $StorageAccountName --resource-group $ResourceGroupName --query "[0].value" -o tsv

Write-Host "Creating blob container '$ContainerName' (if missing)..."
az storage container create --name $ContainerName --account-name $StorageAccountName --account-key $key | Out-Null

Write-Host "Backend storage ready. Update scripts/terraform/backend.tf with:
  resource_group_name  = '$ResourceGroupName'
  storage_account_name = '$StorageAccountName'
  container_name       = '$ContainerName'
then run 'terraform init' in the terraform folder."
