resource "azurerm_virtual_network" "this" {
  name = var.name
  location = var.location
  resource_group_name = var.resource_group_name
  address_space = var.address_space
  dns_servers = var.dns_servers
  tags = var.tags
}
resource "azurerm_subnet" "this" {
  for_each = var.subnets
  name = each.key
  resource_group_name = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes = each.value.address_prefixes
  service_endpoints = each.value.service_endpoints
  private_endpoint_network_policies = each.value.private_endpoint_network_policies
  dynamic "delegation" {
    for_each = each.value.delegation == null ? [] : [each.value.delegation]
    content {
      name = delegation.value.name
      service_delegation {
        name = delegation.value.service_name
        actions = delegation.value.actions
      }
    }
  }
}
resource "azurerm_network_security_group" "this" {
  for_each = var.network_security_groups
  name = each.value.name
  location = var.location
  resource_group_name = var.resource_group_name
  tags = var.tags
}
resource "azurerm_network_security_rule" "this" {
  for_each = { for x in flatten([for nk, n in var.network_security_groups : [for rk, r in n.rules : { key = "${nk}.${rk}", nsg = nk, rule = r }]]) : x.key => x }
  name = each.value.rule.name
  priority = each.value.rule.priority
  direction = each.value.rule.direction
  access = each.value.rule.access
  protocol = each.value.rule.protocol
  source_port_range = each.value.rule.source_port_range
  destination_port_range = each.value.rule.destination_port_range
  source_address_prefix = each.value.rule.source_address_prefix
  destination_address_prefix = each.value.rule.destination_address_prefix
  resource_group_name = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this[each.value.nsg].name
}
resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnet_nsg_associations
  subnet_id = azurerm_subnet.this[each.value.subnet].id
  network_security_group_id = azurerm_network_security_group.this[each.value.nsg].id
}
