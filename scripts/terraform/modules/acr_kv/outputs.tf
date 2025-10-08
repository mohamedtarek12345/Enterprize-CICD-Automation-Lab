output "acr_id" { 
  description = "The resource ID of the Azure Container Registry"
  value       = azurerm_container_registry.acr.id 
}

output "acr_login_server" { 
  description = "The login server URL for the Azure Container Registry"
  value       = azurerm_container_registry.acr.login_server 
}

output "acr_identity_principal_id" {
  description = "The principal ID of the system-assigned identity for ACR"
  value       = azurerm_container_registry.acr.identity[0].principal_id
}

output "kv_id" { 
  description = "The resource ID of the Key Vault"
  value       = azurerm_key_vault.kv.id 
}

output "kv_uri" {
  description = "The URI of the Key Vault"
  value       = azurerm_key_vault.kv.vault_uri
}