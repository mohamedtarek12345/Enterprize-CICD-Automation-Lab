// Terraform main skeleton for CI/CD lab
// - Creates resource group, ACR, AKS (system-assigned identity), Key Vault
// - Assigns AcrPull role to AKS kubelet identity
// - Includes network and VM skeletons. Adjust sizes, networking, and backend/state as needed before applying

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

// Call the network module which creates the VNet, subnets and NSGs
module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

module "acr_kv" {
  source              = "./modules/acr_kv"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  acr_name            = var.acr_name
}

module "aks" {
  source              = "./modules/aks"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  aks_name            = var.aks_name
  node_count          = var.node_count
  node_vm_size        = var.node_vm_size
  aks_subnet_id       = module.network.aks_subnet_id
}

# Optional VM module. Uncomment to provision lab VMs (ensure variables and subnet IDs provided).
#module "vm" {
#  source = "./modules/vm"
#  resource_group_name = azurerm_resource_group.rg.name
#  location = azurerm_resource_group.rg.location
#  vm_admin_user = var.vm_admin_user
#  ssh_public_key_path = var.ssh_public_key_path
#}

// ACR and KeyVault resources are created by module.acr_kv

resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  default_node_pool {
    name            = "default"
    node_count      = var.node_count
    vm_size         = var.node_vm_size
    vnet_subnet_id  = module.network.aks_subnet_id
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin = "azure"
  }
}

// Role assignment: give AKS kubelet identity permission to pull from ACR
resource "azurerm_role_assignment" "acr_pull" {
  scope                = module.acr_kv.acr_id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_identity_object_id
}

// Key Vault access policy for AKS managed identity
resource "azurerm_key_vault_access_policy" "aks_kv_policy" {
  key_vault_id = module.acr_kv.kv_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = module.aks.kubelet_identity_object_id

  secret_permissions = [
    "get",
    "list",
  ]
}

// VM skeletons for hybrid OS testing
/*
VM resource skeletons (examples). To provision VMs, include network_interface, os_disk and source_image_reference blocks.

resource "azurerm_public_ip" "rhel_pip" {
  name                = "${var.rhel_vm_name}-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Dynamic"
  sku                 = "Basic"
}

resource "azurerm_network_interface" "rhel_nic" {
  name                = "${var.rhel_vm_name}-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.rhel_pip.id
  }
}

resource "azurerm_linux_virtual_machine" "rhel_vm" {
  name                  = var.rhel_vm_name
  resource_group_name   = azurerm_resource_group.rg.name
  location              = azurerm_resource_group.rg.location
  size                  = var.vm_size
  admin_username        = var.vm_admin_user
  network_interface_ids = [azurerm_network_interface.rhel_nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "8"
    version   = "latest"
  }

  admin_ssh_key {
    username   = var.vm_admin_user
    public_key = file(var.ssh_public_key_path)
  }
}

resource "azurerm_public_ip" "win_pip" {
  name                = "${var.win_vm_name}-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Dynamic"
  sku                 = "Basic"
}

resource "azurerm_network_interface" "win_nic" {
  name                = "${var.win_vm_name}-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.win_pip.id
  }
}

resource "azurerm_windows_virtual_machine" "win_vm" {
  name                  = var.win_vm_name
  resource_group_name   = azurerm_resource_group.rg.name
  location              = azurerm_resource_group.rg.location
  size                  = var.vm_size
  admin_username        = var.vm_admin_user
  admin_password        = var.vm_admin_password
  network_interface_ids = [azurerm_network_interface.win_nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }
}
*/

// Private endpoint skeleton (optional) - uncomment and provide subnet ids
/*
resource "azurerm_private_endpoint" "acr_pe" {
  name                = "acr-pe"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.vm_subnet.id

  private_service_connection {
    name                           = "acr-psc"
    private_connection_resource_id = azurerm_container_registry.acr.id
    is_manual_connection           = false
    subresource_names              = ["registry"]
  }
}
*/


// Note: provider configuration and required providers are defined in provider.tf
