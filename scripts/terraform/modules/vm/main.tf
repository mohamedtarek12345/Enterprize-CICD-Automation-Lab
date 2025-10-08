

# Network interfaces for VMs
resource "azurerm_network_interface" "vm_nic" {
  count               = var.vm_count
  name                = "${var.resource_group_name}-vm-nic-${count.index}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.vm_subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.common_tags
}

# Local values for consistent tagging
locals {
  common_tags = {
    managed_by = "terraform"
    module     = "vm"
    created_by = "lab-module"
  }
}

# Linux VMs with enhanced security and monitoring
resource "azurerm_linux_virtual_machine" "vm" {
  count                           = var.vm_count
  name                            = "${var.resource_group_name}-vm-${count.index}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.vm_admin_user
  network_interface_ids           = [azurerm_network_interface.vm_nic[count.index].id]
  disable_password_authentication = true

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_type
    disk_size_gb        = 64
  }

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "8_5"
    version   = "latest"
  }

  admin_ssh_key {
    username   = var.vm_admin_user
    public_key = file(var.ssh_public_key_path)
  }

  identity {
    type = "SystemAssigned"
  }

  boot_diagnostics {}

  tags = merge(local.common_tags, {
    name = "${var.resource_group_name}-vm-${count.index}"
  })

  lifecycle {
    ignore_changes = [
      tags["created_date"]
    ]
  }
}

