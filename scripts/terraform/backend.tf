# Backend configuration for storing Terraform state in Azure Storage
terraform {
  backend "azurerm" {
    # These values should be provided via backend-config or environment variables
    # See create-tf-backend.ps1 for automated setup
    resource_group_name  = null # Will be set by backend-config
    storage_account_name = null # Will be set by backend-config
    container_name      = null # Will be set by backend-config
    key                 = "terraform.tfstate"
    
    # Best practices for state storage
    use_azuread_auth     = true    # Use Azure AD authentication
    subscription_id      = null    # Will be set by backend-config
    tenant_id            = null    # Will be set by backend-config
  }

  # Specify minimum provider versions
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0.0"
    }
  }
}
