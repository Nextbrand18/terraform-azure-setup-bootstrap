module "linux_vm" {
  for_each = var.linux_vms
  source   = "../modules/azurerm-linux-vm"

  name                = each.value.name
  location            = azurerm_resource_group.this[each.value.resource_group_key].location
  resource_group_name = azurerm_resource_group.this[each.value.resource_group_key].name
  subnet_id           = module.vnet[each.value.vnet_key].subnet_ids[each.value.subnet_key]

  size                         = each.value.size
  admin_username               = each.value.admin_username
  admin_ssh_public_key         = each.value.admin_ssh_public_key
  os_disk_size_gb              = each.value.os_disk_size_gb
  os_disk_storage_account_type = each.value.os_disk_storage_account_type
  image                        = each.value.image
  zone                         = each.value.zone

  tags = merge(local.common_tags, {
    ResourceGroupKey = each.value.resource_group_key
  })
}
