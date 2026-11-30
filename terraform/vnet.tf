module "vnet" {
  for_each = var.vnets
  source   = "../modules/azurerm-vnet"

  name                = each.value.name
  location            = azurerm_resource_group.this[each.value.resource_group_key].location
  resource_group_name = azurerm_resource_group.this[each.value.resource_group_key].name
  address_space       = each.value.address_space
  dns_servers         = each.value.dns_servers
  subnets             = each.value.subnets
  tags = merge(local.common_tags, {
    ResourceGroupKey = each.value.resource_group_key
  })
}
