# ==============================================================================
# WORKLOAD ROOT MODULE - RESOURCE GROUPS
# ==============================================================================
# Provisions isolated workload Resource Groups defined in `var.resource_groups`.

locals {
  common_tags = merge(var.default_tags, {
    Environment = var.environment
    Region      = var.location
    ManagedBy   = "Terraform"
  })
}

resource "azurerm_resource_group" "workload" {
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = merge(local.common_tags, each.value.tags)
}
