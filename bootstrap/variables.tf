variable "location" {
  description = "Azure region hosting this environment's state Storage Account."
  type        = string
}

variable "state_resource_group_name" {
  description = "Dedicated resource group containing this environment's state Storage Account."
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

variable "containers" {
  description = "Private Blob containers, separated by workload/layer. Include bootstrap and platform."
  type        = set(string)
  validation {
    condition     = length(var.containers) > 0 && alltrue([for name in var.containers : can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", name))])
    error_message = "Container names must be 3-63 lowercase letters, numbers or hyphens, and cannot start or end with a hyphen."
  }
  validation {
    condition     = contains(var.containers, "bootstrap") && contains(var.containers, "workloads")
    error_message = "The containers set must include bootstrap and workloads."
  }
}

variable "replication_type" {
  description = "Storage replication SKU."
  type        = string
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "Choose a supported Azure Storage replication type."
  }
}

variable "shared_access_key_enabled" {
  description = "Set true for first creation; set false after Blob RBAC is assigned and bootstrap state is migrated."
  type        = bool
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
  description = "Protect the backend resource group and its resources from accidental deletion."
  type        = bool
}

variable "public_network_access_enabled" {
  description = "Keep enabled until CI/CD runners have an approved private network path."
  type        = bool
}

variable "private_endpoint_enabled" {
  description = "Create a Blob private endpoint for CI/CD runners with VNet connectivity."
  type        = bool
}

variable "private_endpoint_subnet_id" {
  description = "Subnet resource ID for the optional Blob private endpoint."
  type        = string
  default     = null
  nullable    = true
}

variable "private_dns_zone_ids" {
  description = "Optional Private DNS zone IDs, normally privatelink.blob.core.windows.net."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to backend resources."
  type        = map(string)
}
