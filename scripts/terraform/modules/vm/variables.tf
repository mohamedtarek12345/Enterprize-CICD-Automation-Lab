# Variables with validation and descriptions
variable "resource_group_name" {
  type        = string
  description = "Name of the resource group for VM deployment"
}

variable "location" {
  type        = string
  description = "Azure region for VM deployment"
}

variable "vm_admin_user" {
  type        = string
  description = "Username for VM admin access"
  validation {
    condition     = length(var.vm_admin_user) >= 3
    error_message = "VM admin username must be at least 3 characters long."
  }
}

variable "ssh_public_key_path" {
  type        = string
  description = "Path to SSH public key file for VM authentication"
}

variable "vm_subnet_id" {
  type        = string
  description = "ID of the subnet for VM network interfaces"
}

variable "vm_count" {
  type        = number
  default     = 0
  description = "Number of VMs to create (default: 0)"
  validation {
    condition     = var.vm_count >= 0
    error_message = "VM count must be non-negative."
  }
}

variable "vm_size" {
  type        = string
  default     = "Standard_D2s_v3"
  description = "Size of the VM (default: Standard_D2s_v3)"
}

variable "os_disk_type" {
  type        = string
  default     = "Standard_LRS"
  description = "Type of OS disk (default: Standard_LRS)"
  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS"], var.os_disk_type)
    error_message = "OS disk type must be Standard_LRS, StandardSSD_LRS, or Premium_LRS."
  }
}