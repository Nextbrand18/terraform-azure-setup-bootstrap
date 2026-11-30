variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "preprod", "prod"], var.environment)
    error_message = "environment must be dev, preprod or prod."
  }
}
variable "region" {
  type = string
}
variable "resource_groups" {
  description = "Resource groups keyed by their actual Azure resource-group name."
  type = map(object({
    location = string
    tags     = optional(map(string), {})
  }))
  validation {
    condition     = length(var.resource_groups) > 0
    error_message = "At least one resource group must be declared."
  }
}
variable "vnets" {
  description = "Virtual networks. resource_group_key is the resource-group map key; location is derived from that resource group."
  type = map(object({
    name               = string
    resource_group_key = string
    address_space      = list(string)
    dns_servers        = optional(list(string), [])
    subnets = map(object({
      address_prefixes                  = list(string)
      service_endpoints                 = optional(list(string), [])
      private_endpoint_network_policies = optional(string, "Disabled")
      delegation = optional(object({
        name         = string
        service_name = string
        actions      = list(string)
      }))
    }))
  }))
  default = {}
  validation {
    condition = alltrue([
      for v in values(var.vnets) : contains(keys(var.resource_groups), v.resource_group_key)
    ])
    error_message = "Every VNet resource_group_key must match a key in resource_groups."
  }
}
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
    error_message = "Every VM must reference an existing resource-group key, VNet key and subnet key."
  }
}
variable "default_tags" {
  type    = map(string)
  default = {}
}
