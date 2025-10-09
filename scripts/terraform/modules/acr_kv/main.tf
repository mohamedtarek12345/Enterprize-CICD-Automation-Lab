# Query local Azure identity within the module. This keeps the module self-contained.
data "azurerm_client_config" "current" {}

# Azure Container Registry with security best practices
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  admin_enabled       = false

  # Best practices
  public_network_access_enabled = false  # Require private endpoints
  zone_redundancy_enabled      = true    # Multi-AZ for production
  
  identity {
    type = "SystemAssigned"
  }
}

# Azure Key Vault with security best practices
resource "azurerm_key_vault" "kv" {
  name                        = "${var.resource_group_name}-kv"
  location                    = var.location
  resource_group_name         = var.resource_group_name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  purge_protection_enabled    = var.enable_purge_protection
  soft_delete_retention_days  = 7

  network_acls {
    bypass                    = "AzureServices"
    default_action            = "Deny"
  }
}