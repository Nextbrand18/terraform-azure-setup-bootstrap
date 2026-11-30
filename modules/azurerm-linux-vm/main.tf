resource "azurerm_network_interface" "this" {
  name = "${var.name}-nic"
  location = var.location
  resource_group_name = var.resource_group_name
  accelerated_networking_enabled = var.accelerated_networking_enabled
  ip_configuration {
    name = "internal"
    subnet_id = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
  tags = var.tags
}
resource "azurerm_network_security_group" "this" {
  name = "${var.name}-nsg"
  location = var.location
  resource_group_name = var.resource_group_name
  tags = var.tags
}
resource "azurerm_network_security_rule" "this" {
  for_each = var.nsg_rules
  name = each.key
  priority = each.value.priority
  direction = each.value.direction
  access = each.value.access
  protocol = each.value.protocol
  source_port_range = "*"
  destination_port_range = each.value.destination_port_range
  source_address_prefix = each.value.source_address_prefix
  destination_address_prefix = "*"
  resource_group_name = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this.name
}
resource "azurerm_network_interface_security_group_association" "this" {
  network_interface_id = azurerm_network_interface.this.id
  network_security_group_id = azurerm_network_security_group.this.id
}
resource "azurerm_linux_virtual_machine" "this" {
  name = var.name
  resource_group_name = var.resource_group_name
  location = var.location
  size = var.size
  admin_username = var.admin_username
  network_interface_ids = [azurerm_network_interface.this.id]
  disable_password_authentication = true
  provision_vm_agent = true
  patch_mode = "AutomaticByPlatform"
  patch_assessment_mode = "AutomaticByPlatform"
  encryption_at_host_enabled = var.encryption_at_host_enabled
  secure_boot_enabled = var.secure_boot_enabled
  vtpm_enabled = var.vtpm_enabled
  zone = var.zone
  admin_ssh_key {
    username = var.admin_username
    public_key = var.admin_ssh_public_key
  }
  os_disk {
    caching = "ReadWrite"
    storage_account_type = var.os_disk_storage_account_type
    disk_size_gb = var.os_disk_size_gb
  }
  source_image_reference {
    publisher = var.image.publisher
    offer = var.image.offer
    sku = var.image.sku
    version = var.image.version
  }
  identity { type = "SystemAssigned" }
  boot_diagnostics {}
  tags = var.tags
}
