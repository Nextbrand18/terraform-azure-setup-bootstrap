# ==============================================================================
# MODULE: AZURERM REMOTE BACKEND - RESOURCES
# ==============================================================================
# Provisions an enterprise-hardened Azure Storage Account for Terraform state:
#   - Shared Access Keys DISABLED (forces Entra ID / OIDC RBAC authentication)
#   - Public Blob Access DISABLED & TLS 1.2 minimum enforced
#   - Blob Versioning + Soft Delete enabled for point-in-time state recovery
#   - Optional CanNotDelete Resource Lock preventing accidental deletion

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
    }
  }
}

resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_storage_account" "state" {
  name                            = var.storage_account_name
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = var.replication_type
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false # Enforces Entra ID OAuth/OIDC only
  default_to_oauth_authentication = true

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = var.soft_delete_days
    }

    container_delete_retention_policy {
      days = var.soft_delete_days
    }
  }

  tags = var.tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

resource "azurerm_management_lock" "prevent_delete" {
  count      = var.enable_resource_lock ? 1 : 0
  name       = "lock-prevent-tfstate-deletion"
  scope      = azurerm_resource_group.state.id
  lock_level = "CanNotDelete"
  notes      = "Protects Terraform remote state Storage Account from accidental deletion."
}
