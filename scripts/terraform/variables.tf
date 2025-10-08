variable "resource_group_name" {
  description = "Name of the Azure resource group to create/use"
  type        = string
  default     = "cicd-lab-rg"
}

variable "location" {
  description = "Azure location/region to deploy resources into"
  type        = string
  default     = "eastus"
}

variable "acr_name" {
  description = "Name of the Azure Container Registry to create"
  type        = string
  default     = "cicdlabacr"
}

variable "aks_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "cicd-lab-aks"
}

variable "node_count" {
  description = "Number of nodes for the AKS node pool"
  type        = number
  default     = 3
}

variable "aks_managed_identity_object_id" {
  description = "Object ID of the AKS managed identity (used for role assignments such as AcrPull and KeyVault access)"
  type        = string
  default     = ""
}

variable "node_vm_size" {
  description = "VM size for AKS node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "vm_size" {
  description = "Size for lab VMs (Linux/Windows)"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "rhel_vm_name" {
  description = "Name for the RHEL lab VM"
  type        = string
  default     = "cicd-rhel-01"
}

variable "win_vm_name" {
  description = "Name for the Windows lab VM"
  type        = string
  default     = "cicd-win-01"
}

variable "vm_admin_user" {
  description = "Admin username for lab VMs"
  type        = string
  default     = "labadmin"
}

variable "vm_admin_password" {
  description = "Admin password for Windows VM (use Key Vault in production)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key for Linux VM"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
