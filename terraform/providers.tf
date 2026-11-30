# ==============================================================================
# WORKLOAD ROOT MODULE - PROVIDERS CONFIGURATION (AZURE)
# ==============================================================================
# Dynamically targets the Azure Subscription ID supplied by the environment's
# `terraform.tfvars` file. The `subscription_id` guardrail prevents deploying
# dev configurations into a prod subscription by mistake.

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
  subscription_id = var.subscription_id
}
