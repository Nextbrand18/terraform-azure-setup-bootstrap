variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "storage_account_name" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must be 3-24 lowercase alphanumeric characters."
  }
}

variable "containers" {
  type = set(string)
  validation {
    condition     = length(var.containers) > 0 && alltrue([for name in var.containers : can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", name))])
    error_message = "Container names must be 3-63 lowercase letters, numbers or hyphens."
  }
}

variable "replication_type" {
  type    = string
  default = "ZRS"
}

variable "shared_access_key_enabled" {
  description = "Enable only for initial bootstrap when creating Blob containers before Blob data-plane RBAC is assigned."
  type        = bool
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
  type    = bool
  default = true
}

variable "public_network_access_enabled" {
  type    = bool
  default = true
}

variable "private_endpoint_enabled" {
  type    = bool
  default = false
}

variable "private_endpoint_subnet_id" {
  type     = string
  default  = null
  nullable = true
  validation {
    condition     = !var.private_endpoint_enabled || try(length(trimspace(var.private_endpoint_subnet_id)) > 0, false)
    error_message = "private_endpoint_subnet_id is required when private_endpoint_enabled is true."
  }
}

variable "private_dns_zone_ids" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
