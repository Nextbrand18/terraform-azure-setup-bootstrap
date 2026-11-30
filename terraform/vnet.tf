module "vnet" {
  source = "../modules/azurerm-vnet"
  name = var.vnet.name
  location = var.location
  resource_group_name = data.azurerm_resource_group.workload.name
  address_space = var.vnet.address_space
  subnets = {
    for name, subnet in var.vnet.subnets : name => {
      address_prefixes = subnet.address_prefixes
      service_endpoints = subnet.service_endpoints
    }
  }
  tags = local.common_tags
}
