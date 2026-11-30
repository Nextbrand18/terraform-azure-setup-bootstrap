data "azurerm_resource_group" "workload" {
  name = var.resource_group_name
}
locals {
  common_tags = merge(var.default_tags, {
    Environment = var.environment
    Location = var.location
    ManagedBy = "Terraform"
  })
}
