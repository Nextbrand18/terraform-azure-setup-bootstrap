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
  # Set ARM_SUBSCRIPTION_ID in the shell/runner or select the subscription
  # in the Azure CLI context. Subscription IDs are not Terraform variables.
}
