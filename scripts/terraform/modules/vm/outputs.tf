output "vm_ids" {
  description = "List of VM resource ids created by this module"
  value       = try([for v in azurerm_linux_virtual_machine.vm : v.id], [])
}

output "nic_ids" {
  description = "List of NIC ids created by this module"
  value       = try([for n in azurerm_network_interface.vm_nic : n.id], [])
}

output "vm_names" {
  description = "List of VM names created by this module"
  value       = try([for v in azurerm_linux_virtual_machine.vm : v.name], [])
}

output "vm_identity_principal_ids" {
  description = "List of principal IDs for VM managed identities"
  value       = try([for v in azurerm_linux_virtual_machine.vm : v.identity[0].principal_id], [])
  }


