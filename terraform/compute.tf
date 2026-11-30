module "linux_vm" {
  source = "../modules/azurerm-linux-vm"
  count = var.vm.enabled ? 1 : 0
  name = var.vm.name
  location = var.location
  resource_group_name = data.azurerm_resource_group.workload.name
  subnet_id = module.vnet.subnet_ids[var.vm.subnet_name]
  size = var.vm.size
  admin_username = var.vm.admin_username
  admin_ssh_public_key = var.vm.admin_ssh_public_key
  zone = var.vm.zone
  tags = local.common_tags
  nsg_rules = {
    ssh_from_admin_network = {
      priority = 100
      direction = "Inbound"
      access = "Allow"
      protocol = "Tcp"
      destination_port_range = "22"
      source_address_prefix = "10.0.0.0/8"
    }
  }
}
