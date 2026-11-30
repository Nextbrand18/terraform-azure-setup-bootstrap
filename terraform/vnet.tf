# ==============================================================================
# WORKLOAD ROOT MODULE - VIRTUAL NETWORKS (VNETS)
# ==============================================================================
# Loops over `var.vnets` and invokes `modules/azurerm-vnet`.

module "vnets" {
  source   = "../modules/azurerm-vnet"
  for_each = var.vnets

  name                = each.key
  resource_group_name = azurerm_resource_group.workload[each.value.resource_group_key].name
  location            = azurerm_resource_group.workload[each.value.resource_group_key].location
  address_space       = each.value.address_space
  dns_servers         = each.value.dns_servers
  enable_nat_gateway  = each.value.enable_nat_gateway
  subnets             = each.value.subnets
  tags                = merge(local.common_tags, each.value.tags)
}
