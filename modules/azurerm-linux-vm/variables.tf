variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "size" {
  type    = string
  default = "Standard_B2s"
}
variable "admin_username" {
  type    = string
  default = "azureadmin"
}
variable "admin_ssh_public_key" {
  type      = string
  sensitive = true
}
variable "os_disk_size_gb" {
  type    = number
  default = 64
}
variable "os_disk_storage_account_type" {
  type    = string
  default = "Premium_LRS"
}
variable "accelerated_networking_enabled" {
  type    = bool
  default = false
}
variable "encryption_at_host_enabled" {
  type    = bool
  default = true
}
variable "secure_boot_enabled" {
  type    = bool
  default = true
}
variable "vtpm_enabled" {
  type    = bool
  default = true
}
variable "zone" {
  type    = string
  default = null
}
variable "image" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}
variable "nsg_rules" {
  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    destination_port_range = string
    source_address_prefix  = string
  }))
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
