# ==============================================================================
# BOOTSTRAP BACKEND FACTORY (AZURE)
# ==============================================================================
# Calls the reusable `modules/azurerm-backend` module to create:
#   1. Central Management Storage Account (holds bootstrap's own state file).
#   2. Isolated Storage Accounts per Region/Environment inside their respective
#      Azure Subscriptions (dev, prod, etc.).
#
# Note on Storage Account Naming:
#   Azure Storage Account names must be 3-24 characters, lowercase letters and
#   numbers ONLY (no hyphens). Format: st<org_prefix>tf<region_short><env>01
#   Example: stacmetfuksdev01 (16 chars)

# 1. Central Management Backend (Self-Hosting Bootstrap State)
module "management_backend" {
  source = "../modules/azurerm-backend"

  resource_group_name  = "rg-tfstate-mgmt-${var.management_region_short}-01"
  storage_account_name = "st${var.org_prefix}tf${var.management_region_short}mgmt01"
  location             = var.management_location
  replication_type     = "ZRS"
  soft_delete_days     = 30
  enable_resource_lock = true

  tags = merge(var.default_tags, {
    Environment = "management"
    Region      = var.management_location
  })
}

# 2. Development Subscription Backends (Filtered from var.backends)
module "dev_backends" {
  source   = "../modules/azurerm-backend"
  for_each = { for k, v in var.backends : k => v if v.environment == "dev" }

  providers = {
    azurerm = azurerm.dev
  }

  resource_group_name  = "rg-tfstate-${each.value.environment}-${each.value.region_short}-01"
  storage_account_name = "st${var.org_prefix}tf${each.value.region_short}${each.value.environment}01"
  location             = each.value.location
  replication_type     = each.value.replication_type
  soft_delete_days     = each.value.soft_delete_days
  enable_resource_lock = each.value.enable_resource_lock

  tags = merge(var.default_tags, {
    Environment = each.value.environment
    Region      = each.value.location
  })
}

# 3. Production Subscription Backends (Filtered from var.backends)
module "prod_backends" {
  source   = "../modules/azurerm-backend"
  for_each = { for k, v in var.backends : k => v if v.environment == "prod" }

  providers = {
    azurerm = azurerm.prod
  }

  resource_group_name  = "rg-tfstate-${each.value.environment}-${each.value.region_short}-01"
  storage_account_name = "st${var.org_prefix}tf${each.value.region_short}${each.value.environment}01"
  location             = each.value.location
  replication_type     = each.value.replication_type
  soft_delete_days     = each.value.soft_delete_days
  enable_resource_lock = each.value.enable_resource_lock

  tags = merge(var.default_tags, {
    Environment = each.value.environment
    Region      = each.value.location
  })
}
