# Private endpoints for ACR and Key Vault (skeleton)

# Replace resource ids with the real resources created or import them into Terraform state

# example for ACR Private Endpoint
# resource "azurerm_private_endpoint" "acr_pe" {
#   name                = "acr-pe"
#   location            = var.location
#   resource_group_name = var.resource_group_name
#   subnet_id           = azurerm_subnet.vm_subnet.id
#   private_service_connection {
#     name                           = "acr-psc"
#     private_connection_resource_id = azurerm_container_registry.acr.id
#     is_manual_connection           = false
#     subresource_names              = ["registry"]
#   }
# }

# example for Key Vault Private Endpoint
# resource "azurerm_private_endpoint" "kv_pe" {
#   name                = "kv-pe"
#   location            = var.location
#   resource_group_name = var.resource_group_name
#   subnet_id           = azurerm_subnet.vm_subnet.id
#   private_service_connection {
#     name                           = "kv-psc"
#     private_connection_resource_id = azurerm_key_vault.kv.id
#     is_manual_connection           = false
#     subresource_names              = ["vault"]
#   }
# }

# Note: To use private endpoints, create the target resources (ACR, Key Vault) first or import them into Terraform state.