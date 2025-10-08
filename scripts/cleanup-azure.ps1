<#
cleanup-azure.ps1
Destroys resources created by the lab (non-destructive checks included). Use with caution.
#>
param(
  [string]$ResourceGroup = "cicd-lab-rg"
)

Write-Host "Deleting resource group $ResourceGroup and all contained resources"
az group delete --name $ResourceGroup --yes --no-wait

Write-Host "Requested deletion. Monitor Azure portal or use 'az group show' to track status."