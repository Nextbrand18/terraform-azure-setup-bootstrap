variable "linux_vms" {
  description = "Linux VMs. Resource group and location are resolved through resource_group_key."
  type = map(object({
    name                         = string
    resource_group_key            = string
    vnet_key                     = string
    subnet_key                   = string
    size                         = optional(string, "Standard_B2s")
    admin_username               = optional(string, "azureadmin")
    admin_ssh_public_key         = string
    os_disk_size_gb              = optional(number, 64)
    os_disk_storage_account_type = optional(string, "Premium_LRS")
    image = optional(object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    }), {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts-gen2"
      version   = "latest"
    })
    zone = optional(string)
  }))
  default = {}
  validation {
    condition = alltrue([
      for vm in values(var.linux_vms) :
      contains(keys(var.resource_groups), vm.resource_group_key) &&
      contains(keys(var.vnets), vm.vnet_key) &&
      try(contains(keys(var.vnets[vm.vnet_key].subnets), vm.subnet_key), false)
    ])
    error_message = "Every VM must reference an existing resource_groups key, VNet key and subnet key."
  }
}
