terraform {
  required_version = ">= 1.9.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  use_oidc            = true
  storage_use_azuread = !var.shared_access_key_enabled
  # Subscription and OIDC identity come from ARM_SUBSCRIPTION_ID,
  # ARM_CLIENT_ID, ARM_TENANT_ID and ARM_USE_OIDC.
}
