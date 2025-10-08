variable "resource_group_name" {
  type        = string
  description = "Name of the resource group where ACR and Key Vault will be created"
}

variable "location" {
  type        = string
  description = "Azure region where resources will be created"
}

variable "acr_name" {
  type        = string
  description = "Name of the Azure Container Registry"
}

variable "enable_purge_protection" { 
  type        = bool
  default     = false
  description = "Whether to enable purge protection on Key Vault (recommended for production)"
}
