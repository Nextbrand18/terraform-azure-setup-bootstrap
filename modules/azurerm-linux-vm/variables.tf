# ==============================================================================
# MODULE: AZURERM LINUX VIRTUAL MACHINE - VARIABLES
# ==============================================================================
# Reusable Linux VM module featuring:
#   - Network Security Group (NSG) with dynamic ingress rules
#   - Password authentication disabled (SSH public key only)
#   - System-Assigned Managed Identity enabled by default
#   - Standard_LRS / Premium_LRS OS disk customization

variable "name" {
  description = "Name of the Linux Virtual Machine."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for the VM and NIC."
  type        = string
}

variable "subnet_id" {
  description = "Resource ID of the Subnet where the VM NIC will be attached."
  type        = string
}

variable "vm_size" {
  description = "Azure VM SKU size (e.g., Standard_B2s, Standard_D2s_v5)."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Local administrator username on the Linux VM."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key string used for passwordless SSH login."
  type        = string
}

variable "os_disk_type" {
  description = "Storage account type for the OS disk (Standard_LRS, StandardSSD_LRS, Premium_LRS)."
  type        = string
  default     = "StandardSSD_LRS"
}

variable "os_disk_size_gb" {
  description = "Size of the OS disk in GB."
  type        = number
  default     = 30
}

variable "source_image" {
  description = "Marketplace Linux image reference (defaults to Ubuntu 24.04 LTS)."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

variable "nsg_rules" {
  description = "Map of Network Security Group inbound rules attached to the VM NIC."
  type = map(object({
    priority                   = number
    direction                  = optional(string, "Inbound")
    access                     = optional(string, "Allow")
    protocol                   = string
    source_port_range          = optional(string, "*")
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = optional(string, "*")
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to the VM, NIC, and NSG."
  type        = map(string)
  default     = {}
}
