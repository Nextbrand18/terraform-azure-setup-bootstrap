variable "location" {
  description = "Azure region hosting this environment's state Storage Account."
  type        = string
}
variable "state_resource_group_name" {
  description = "Resource group containing this environment's state Storage Account."
  type        = string
}
variable "state_storage_account_name" {
  description = "Globally unique Azure Storage Account name (3-24 lowercase letters/numbers)."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.state_storage_account_name))
    error_message = "Storage account name must be 3-24 lowercase alphanumeric characters."
  }
}
variable "container_name" {
  description = "Private Blob container holding this environment's Terraform state."
  type        = string
}
variable "replication_type" {
  description = "Storage replication SKU."
  type        = string
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "Choose a supported Azure Storage replication type."
  }
}
variable "soft_delete_days" {
  description = "Blob and container soft-delete retention in days."
  type        = number
  validation {
    condition     = var.soft_delete_days >= 7 && var.soft_delete_days <= 365
    error_message = "Retention must be between 7 and 365 days."
  }
}
variable "enable_resource_lock" {
  description = "Protect the state Storage Account from accidental deletion."
  type        = bool
}
variable "public_network_access_enabled" {
  description = "Keep enabled until runners have an approved private/network path."
  type        = bool
}
variable "tags" {
  type = map(string)
}
