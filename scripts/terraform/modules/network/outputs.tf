output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.this.id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = azurerm_subnet.aks_subnet.id
}

output "vm_subnet_id" {
  description = "ID of the VM subnet"
  value       = azurerm_subnet.vm_subnet.id
}

output "nsg_aks_id" {
  description = "ID of AKS NSG"
  value       = azurerm_network_security_group.nsg_aks.id
}

output "nsg_vm_id" {
  description = "ID of VM NSG"
  value       = azurerm_network_security_group.nsg_vm.id
}
