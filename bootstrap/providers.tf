# ==============================================================================
# BOOTSTRAP PROVIDERS CONFIGURATION (AZURE)
# ==============================================================================
# Configures Terraform and the AzureRM / AzureAD providers.
# - Default `azurerm` provider targets the central Management / Platform Subscription
#   where the bootstrap's own self-hosted state file resides.
# - Aliased `azurerm` providers target isolated workload subscriptions (Dev, Prod)
#   so bootstrap can stamp out regional state storage directly inside each subscription.

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }
}

# Default Provider: Management / Shared Services Subscription
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = var.management_subscription_id
}

# Aliased Provider: Development Subscription
provider "azurerm" {
  alias = "dev"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = var.subscription_ids["dev"]
}

# Aliased Provider: Production Subscription
provider "azurerm" {
  alias = "prod"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = var.subscription_ids["prod"]
}

# Entra ID (Azure AD) Provider for App Registrations, Service Principals & OIDC Federated Credentials
provider "azuread" {}
