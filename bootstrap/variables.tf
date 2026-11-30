variable "location" {
  description = "Azure region for the central Terraform state storage account. Workload regions are independent."
  type        = string
  default     = "uksouth"
}

variable "state_resource_group_name" {
  description = "Resource group containing the central Terraform state storage account."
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
  description = "Single private Blob container holding all environment/region state blobs."
  type        = string
  default     = "tfstate"
}

variable "replication_type" {
  description = "Storage replication. Confirm the selected SKU is available in the chosen state-storage region."
  type        = string
  default     = "ZRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "Choose a supported Azure Storage replication type."
  }
}

variable "soft_delete_days" {
  type    = number
  default = 30
  validation {
    condition     = var.soft_delete_days >= 7 && var.soft_delete_days <= 365
    error_message = "Retention must be between 7 and 365 days."
  }
}

variable "enable_resource_lock" {
  description = "Protect the state storage account from accidental deletion."
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Keep enabled until GitHub-hosted runners have an approved private/network path to the storage account."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
