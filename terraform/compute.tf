# ==============================================================================
# WORKLOAD ROOT MODULE - LINUX VIRTUAL MACHINES
# ==============================================================================
# Loops over `var.virtual_machines` and invokes `modules/azurerm-linux-vm`,
# resolving the target subnet ID dynamically from `module.vnets`.

module "virtual_machines" {
  source   = "../modules/azurerm-linux-vm"
  for_each = var.virtual_machines

  name                 = each.key
  resource_group_name  = azurerm_resource_group.workload[each.value.resource_group_key].name
  location             = azurerm_resource_group.workload[each.value.resource_group_key].location
  subnet_id            = module.vnets[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  vm_size              = each.value.vm_size
  admin_username       = each.value.admin_username
  admin_ssh_public_key = each.value.admin_ssh_public_key
  os_disk_type         = each.value.os_disk_type
  os_disk_size_gb      = each.value.os_disk_size_gb
  nsg_rules            = each.value.nsg_rules
  tags                 = merge(local.common_tags, each.value.tags)
}
