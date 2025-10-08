<#
Writes `backend.tf` using provided values and optionally runs `terraform init`.
Usage:
  .\write-backend-and-init.ps1 -ResourceGroupName tfstate-rg -StorageAccountName mylabtfstateacct001 -ContainerName tfstate -Key lab.terraform.tfstate -Init
#>

param(
  [Parameter(Mandatory=$true)][string]$ResourceGroupName,
  [Parameter(Mandatory=$true)][string]$StorageAccountName,
  [Parameter(Mandatory=$true)][string]$ContainerName,
  [string]$Key = "lab.terraform.tfstate",
  [switch]$Init
)

$backendPath = Join-Path -Path (Get-Location) -ChildPath "backend.tf"

$backendContent = @"
terraform {
  backend "azurerm" {
    resource_group_name  = "$ResourceGroupName"
    storage_account_name = "$StorageAccountName"
    container_name       = "$ContainerName"
    key                  = "$Key"
  }
}
"@

Write-Host "Writing backend configuration to $backendPath"
Set-Content -Path $backendPath -Value $backendContent -Encoding UTF8

if ($Init.IsPresent) {
  Write-Host "Running 'terraform init'..."
  Push-Location (Get-Location)
  terraform init
  Pop-Location
}
