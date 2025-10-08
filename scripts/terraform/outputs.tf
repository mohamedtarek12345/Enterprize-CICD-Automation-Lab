output "resource_group_name" {
  description = "The name of the resource group created"
  value       = azurerm_resource_group.rg.name
}

output "acr_login_server" {
  description = "ACR login server"
  value       = azurerm_container_registry.acr.login_server
}

output "aks_cluster_name" {
  description = "AKS cluster name"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "vnet_id" {
  description = "VNet id created for the lab"
  value       = azurerm_virtual_network.vnet.id
}

output "aks_subnet_id" {
  description = "AKS subnet id"
  value       = azurerm_subnet.aks_subnet.id
}

output "vm_subnet_id" {
  description = "VM subnet id"
  value       = azurerm_subnet.vm_subnet.id
}

// Add outputs for VM public IPs and kubeconfig as you add those resources to the Terraform configuration.
