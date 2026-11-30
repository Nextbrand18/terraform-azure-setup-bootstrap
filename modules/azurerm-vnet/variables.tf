variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "address_space" {
  type = list(string)
  validation {
    condition     = length(var.address_space) > 0
    error_message = "At least one VNet address prefix is required."
  }
}
variable "dns_servers" {
  type    = list(string)
  default = []
}
variable "subnets" {
  type = map(object({
    address_prefixes                  = list(string)
    service_endpoints                 = optional(list(string), [])
    private_endpoint_network_policies = optional(string, "Disabled")
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }))
  }))
}
variable "network_security_groups" {
  type = map(object({
    name = string
    rules = map(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = optional(string, "*")
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = optional(string, "*")
    }))
  }))
  default = {}
}
variable "subnet_nsg_associations" {
  type    = map(object({ subnet = string, nsg = string }))
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
