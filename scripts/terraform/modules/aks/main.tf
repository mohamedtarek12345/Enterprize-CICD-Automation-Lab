// AKS module: creates a managed cluster using provided subnet id.
resource "azurerm_kubernetes_cluster" "this" {
  name                = var.aks_name
  location            = var.location
  resource_group_name = var.resource_group_name

  default_node_pool {
    name            = "default"
    node_count      = var.node_count
    vm_size         = var.node_vm_size
    vnet_subnet_id  = var.aks_subnet_id
  }

  identity { type = "SystemAssigned" }

  network_profile { network_plugin = "azure" }
}
