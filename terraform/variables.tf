# ==============================================================================
# WORKLOAD ROOT MODULE - UNIFIED INPUT VARIABLES (MAP OF OBJECTS)
# ==============================================================================
# Single variable file shared across all resource files (resource_groups.tf,
# vnet.tf, compute.tf). Uses `map(object(...))` so environments can declare
# zero, one, or many instances of each resource declaratively in `terraform.tfvars`.

variable "subscription_id" {
  description = "Target Azure Subscription ID for this environment (guardrail)."
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)."
  type        = string
}

variable "location" {
  description = "Primary Azure region for this deployment (e.g., uksouth, eastus)."
  type        = string
}

variable "default_tags" {
  description = "Baseline governance tags merged onto every resource."
  type        = map(string)
  default     = {}
}

# 1. Resource Groups Map
variable "resource_groups" {
  description = "Map of workload Resource Groups to create."
  type = map(object({
    location = optional(string) # Defaults to var.location if omitted
    tags     = optional(map(string), {})
  }))
  default = {}
}

# 2. Virtual Networks Map
variable "vnets" {
  description = "Map of Virtual Networks to deploy using `modules/azurerm-vnet`."
  type = map(object({
    resource_group_key = string # References a key in var.resource_groups
    address_space      = list(string)
    dns_servers        = optional(list(string), [])
    enable_nat_gateway = optional(bool, false)
    subnets = map(object({
      address_prefixes  = list(string)
      service_endpoints = optional(list(string), [])
      attach_nat        = optional(bool, false)
    }))
    tags = optional(map(string), {})
  }))
  default = {}
}

# 3. Linux Virtual Machines Map
variable "virtual_machines" {
  description = "Map of Linux VMs to deploy using `modules/azurerm-linux-vm`."
  type = map(object({
    resource_group_key   = string # References a key in var.resource_groups
    vnet_key           = string # References a key in var.vnets
    subnet_name          = string # References a subnet key inside that VNet
    vm_size              = optional(string, "Standard_B2s")
    admin_username       = optional(string, "azureuser")
    admin_ssh_public_key = string
    os_disk_type         = optional(string, "StandardSSD_LRS")
    os_disk_size_gb      = optional(number, 30)
    nsg_rules = optional(map(object({
      priority               = number
      protocol               = string
      destination_port_range = string
      source_address_prefix  = string
    })), {})
    tags = optional(map(string), {})
  }))
  default = {}
}
