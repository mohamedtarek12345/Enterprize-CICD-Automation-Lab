<#
setup-keyvault.ps1
Creates an Azure Key Vault and stores example secrets used by the lab.

Usage (examples):
# Provide a SecureString password:
# Example usage (prefer interactive SecureString or reading from Key Vault):
# pwsh ./scripts/setup-keyvault.ps1 -ResourceGroup cicd-lab-rg -Location eastus -KeyVaultName cicdLabKV -VmAdminPassword (ConvertTo-SecureString '<secure-password>' -AsPlainText -Force)
# Or provide a PSCredential (recommended on Windows):
# $cred = Get-Credential -UserName 'labadmin'
# pwsh ./scripts/setup-keyvault.ps1 -ResourceGroup cicd-lab-rg -Location eastus -KeyVaultName cicdLabKV -VmAdminCredential $cred

#>

<#
setup-keyvault.ps1
Creates an Azure Key Vault and stores example secrets used by the lab.

Usage (examples):
# Provide a SecureString password:
# pwsh ./scripts/setup-keyvault.ps1 -ResourceGroup cicd-lab-rg -Location eastus -KeyVaultName cicdLabKV -VmAdminPassword (ConvertTo-SecureString '<secure-password>' -AsPlainText -Force)
# Or provide a PSCredential (recommended on Windows):
# $cred = Get-Credential -UserName 'labadmin'
# pwsh ./scripts/setup-keyvault.ps1 -ResourceGroup cicd-lab-rg -Location eastus -KeyVaultName cicdLabKV -VmAdminCredential $cred
#>

param(
    [string]$ResourceGroup = "cicd-lab-rg",
    [string]$Location = "eastus",
    [string]$KeyVaultName = "cicdLabKV",
    [SecureString]$VmAdminPassword = $null,
    [System.Management.Automation.PSCredential]$VmAdminCredential = $null
)

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI 'az' not found in PATH. Please install and 'az login' before running this script."
    exit 2
}

Write-Host "Creating Key Vault '$KeyVaultName' in resource group '$ResourceGroup' (location: $Location)"

az keyvault create --name $KeyVaultName --resource-group $ResourceGroup --location $Location --sku standard | Out-Null

if ($VmAdminCredential -ne $null) {
    Write-Host "Storing VM admin password from PSCredential as secret 'vm-admin-password'"
    $plainPwd = $VmAdminCredential.GetNetworkCredential().Password
    az keyvault secret set --vault-name $KeyVaultName --name vm-admin-password --value $plainPwd | Out-Null
    # Clear plaintext variable
    $plainPwd = ""
} elseif ($VmAdminPassword -ne $null) {
    Write-Host "Storing VM admin password as secret 'vm-admin-password'"
    # Convert SecureString to plaintext for az CLI -- advise to use managed identities in production.
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($VmAdminPassword)
    $plainPwd = [Runtime.InteropServices.Marshal]::PtrToStringAuto($ptr)
    az keyvault secret set --vault-name $KeyVaultName --name vm-admin-password --value $plainPwd | Out-Null
    # Clear plaintext variable
    $plainPwd = ""
} else {
    Write-Host "No VM admin password provided; skipping secret storage for 'vm-admin-password'"
}

    Write-Host "Key Vault setup complete. NOTE: For production, lock down access policies and use Managed Identities."
