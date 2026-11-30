variable "subscription_id" { type = string }
variable "location" { type = string }
variable "environment" {
  type = string
  validation {
    condition = contains(["dev", "test", "prod"], var.environment)
    error_message = "Environment must be dev, test or prod."
  }
}
variable "resource_group_name" { type = string }
variable "vnet" {
  type = object({
    name = string
    address_space = list(string)
    subnets = map(object({
      address_prefixes = list(string)
      service_endpoints = optional(list(string), [])
    }))
  })
}
variable "vm" {
  type = object({
    enabled = optional(bool, true)
    name = string
    size = optional(string, "Standard_B2s")
    subnet_name = string
    admin_username = optional(string, "azureadmin")
    admin_ssh_public_key = string
    zone = optional(string)
  })
  sensitive = true
}
variable "default_tags" { type = map(string), default = {} }
