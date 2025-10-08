variable "resource_group_name" {
  description = "Resource group name where network resources will be created"
  type        = string
}

variable "location" {
  description = "Azure region for network resources"
  type        = string
}

variable "vnet_cidr" {
  description = "CIDR for the virtual network"
  type        = string
  default     = "10.1.0.0/16"
}

variable "aks_subnet_prefix" {
  description = "CIDR prefix for AKS subnet"
  type        = string
  default     = "10.1.1.0/24"
}

variable "vm_subnet_prefix" {
  description = "CIDR prefix for VM subnet"
  type        = string
  default     = "10.1.2.0/24"
}
