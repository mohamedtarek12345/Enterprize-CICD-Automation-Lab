<#
run-terraform.ps1

Helper to initialize and plan Terraform in this workspace on Windows / PowerShell.
This script does not apply changes. It validates and produces a plan file.

Usage:
  ./scripts/run-terraform.ps1 -WorkingDir scripts/terraform -AutoApprove:$false

#>

param(
  [string]$WorkingDir = "scripts/terraform",
  [switch]$AutoApprove
)

Push-Location $PSScriptRoot
try {
  Set-Location (Join-Path $PSScriptRoot ".." | Resolve-Path)
  $tfDir = Resolve-Path $WorkingDir
  Write-Host "Running Terraform in $tfDir"

  if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Error "terraform CLI not found in PATH. Install Terraform 1.0+ and try again."
    exit 2
  }

  Push-Location $tfDir
  terraform init -input=false
  terraform validate
  $planFile = "plan.out"
  terraform plan -out=$planFile

  if ($AutoApprove.IsPresent) {
    Write-Host "AutoApprove requested. To apply run: terraform apply $planFile"
  } else {
    Write-Host "Plan saved to $planFile. Review then run: terraform apply $planFile"
  }
}
finally {
  Pop-Location -ErrorAction SilentlyContinue
  Pop-Location -ErrorAction SilentlyContinue
}
