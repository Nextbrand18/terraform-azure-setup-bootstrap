# ==============================================================================
# MODULE: AZURERM VIRTUAL NETWORK (VNET) - VARIABLES
# ==============================================================================
# Highly reusable VNet module supporting arbitrary subnets, optional NAT Gateway,
# and custom DNS servers.

variable "name" {
  description = "Name of the Virtual Network."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group where the VNet will be created."
  type        = string
}

variable "location" {
  description = "Azure region for the VNet."
  type        = string
}

variable "address_space" {
  description = "List of CIDR blocks assigned to the Virtual Network."
  type        = list(string)
}

variable "dns_servers" {
  description = "Optional list of custom DNS server IP addresses."
  type        = list(string)
  default     = []
}

variable "enable_nat_gateway" {
  description = "Whether to provision a Standard NAT Gateway for outbound internet access."
  type        = bool
  default     = false
}

variable "subnets" {
  description = "Map of subnets to create inside the VNet."
  type = map(object({
    address_prefixes  = list(string)
    service_endpoints = optional(list(string), [])
    attach_nat        = optional(bool, false)
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }), null)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to all network resources."
  type        = map(string)
  default     = {}
}
