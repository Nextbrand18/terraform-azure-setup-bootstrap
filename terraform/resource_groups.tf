locals {
  common_tags = merge(var.default_tags, {
    Environment = var.environment
    Region      = var.region
    ManagedBy   = "Terraform"
  })
}

resource "azurerm_resource_group" "this" {
  for_each = var.resource_groups

  name     = each.key
  location = each.value.location
  tags = merge(local.common_tags, each.value.tags, {
    ResourceGroupKey = each.key
  })
}
