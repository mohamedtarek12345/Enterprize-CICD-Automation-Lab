<#
provision-azure.ps1
PowerShell script that provisions Azure resources for the CI/CD lab.

Notes before running:
- Requires 'az' CLI installed and logged in (az login).
- Run in PowerShell / pwsh.exe.
- This script uses parameter defaults; override as needed.
- This is idempotent: it will try to create resources if they don't exist.

Security: replace placeholder passwords and secure credentials via Azure Key Vault in production.
#>

param(
    [string]$SubscriptionId = "",
    [string]$Location = "eastus",
    [string]$ResourceGroup = "cicd-lab-rg",
    [string]$AcrName = "cicdlabacr",
    [string]$AksName = "cicd-lab-aks",
    [int]$AksNodeCount = 3,
    [string]$VmAdminUser = "labadmin",
    [string]$VmAdminPassword = "", # For security leave empty and pass a SecureString or use Key Vault
    [string]$RhelVmName = "cicd-rhel-01",
    [string]$WinVmName = "cicd-win-01",
    [string]$SshPublicKeyPath = "$HOME\.ssh\id_rsa.pub"
)

Write-Host "Starting Azure provisioning for CI/CD lab..."

if ($SubscriptionId -ne "") {
    Write-Host "Setting subscription to $SubscriptionId"
    az account set --subscription $SubscriptionId
}

# Preflight checks
Write-Host "Running preflight checks..."
try {
    $azAccount = az account show --output json | ConvertFrom-Json
    Write-Host "Azure CLI logged in as subscription: $($azAccount.id)"
} catch {
    Write-Host "ERROR: az CLI not logged in. Run 'az login' before continuing."; exit 1
}

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: az CLI not found in PATH"; exit 1
}

if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "WARNING: kubectl not found. kubeconfig operations will fail until kubectl is installed.";
}

# Check ACR name availability
Write-Host "Checking ACR name availability for '$AcrName'"
$acrCheck = az acr check-name --name $AcrName --query nameAvailable -o tsv 2>$null
if ($acrCheck -eq "false") {
    Write-Host "WARNING: ACR name '$AcrName' is not available. Choose a globally unique name and re-run the script.";
}

# Prompt for VM password if not supplied. Prefer passing a SecureString or using Key Vault.
if ([string]::IsNullOrWhiteSpace($VmAdminPassword)) {
    if ($Host.UI.RawUI.KeyAvailable -or $PSVersionTable.PSEdition -eq 'Core') {
        Write-Host "VM admin password not supplied. Prompting for a secure password (will not be stored)."
        $securePwd = Read-Host -AsSecureString -Prompt "Enter VM admin password (will be used for Windows VM)"
        $VmAdminPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePwd))
    } else {
        Write-Host "ERROR: VM admin password not supplied and interactive prompt not available. Pass -VmAdminPassword or use Key Vault."; exit 1
    }
}

# 1) Create resource group
Write-Host "Creating resource group $ResourceGroup in $Location"
az group create --name $ResourceGroup --location $Location | ConvertFrom-Json | Out-Null

# 2) Create ACR (Azure Container Registry)
Write-Host "Creating ACR: $AcrName"
az acr create --resource-group $ResourceGroup --name $AcrName --sku Standard --admin-enabled false | ConvertFrom-Json | Out-Null

# 2.1) Create Azure Key Vault and store secrets (optional)
$defaultKvName = "$($ResourceGroup)-kv"
Write-Host "Creating Key Vault: $defaultKvName (recommended for storing secrets such as VM passwords and Jenkins admin tokens)"
az keyvault create --name $defaultKvName --resource-group $ResourceGroup --location $Location --sku standard | Out-Null

# If a non-default VM admin password was supplied, store it in the Key Vault. Prefer passing a SecureString and using the setup-keyvault helper.
if (-not [string]::IsNullOrWhiteSpace($VmAdminPassword)) {
    Write-Host "Storing VM admin password into Key Vault secret 'vm-admin-password'"
    az keyvault secret set --vault-name $defaultKvName --name vm-admin-password --value $VmAdminPassword | Out-Null
} else {
    Write-Host "Note: no VM admin password was supplied. You can run scripts/setup-keyvault.ps1 to store secure secrets in Key Vault instead."
}

# 3) Create AKS with managed identity and attach ACR
Write-Host "Creating AKS cluster: $AksName"
az aks create --resource-group $ResourceGroup --name $AksName --node-count $AksNodeCount --enable-managed-identity --generate-ssh-keys --attach-acr $AcrName --enable-addons monitoring --kubernetes-version 1.24.0 | ConvertFrom-Json | Out-Null

# 4) Get AKS credentials locally
Write-Host "Fetching AKS credentials (kubectl context updated)"
az aks get-credentials --resource-group $ResourceGroup --name $AksName --overwrite-existing | Out-Null

# 5) Create simple Linux and Windows VMs for hybrid testing
Write-Host "Creating RHEL VM: $RhelVmName"
az vm create --resource-group $ResourceGroup --name $RhelVmName --image RHEL --admin-username $VmAdminUser --ssh-key-values $SshPublicKeyPath --size Standard_D2s_v3 | ConvertFrom-Json | Out-Null

Write-Host "Creating Windows Server VM: $WinVmName"
az vm create --resource-group $ResourceGroup --name $WinVmName --image Win2019Datacenter --admin-username $VmAdminUser --admin-password $VmAdminPassword --size Standard_D2s_v3 | ConvertFrom-Json | Out-Null

Write-Host "Provisioning complete. Next: install ingress, Jenkins, Flux, and observability stack using the provided scripts."