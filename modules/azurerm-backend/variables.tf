# ==============================================================================
# MODULE: AZURERM REMOTE BACKEND - VARIABLES
# ==============================================================================

variable "resource_group_name" {
  description = "Name of the dedicated Resource Group for Terraform state."
  type        = string
}

variable "storage_account_name" {
  description = "Globally unique Storage Account name (3-24 lowercase alphanumeric chars)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must be 3-24 lowercase alphanumeric characters."
  }
}

variable "location" {
  description = "Azure region where the Resource Group and Storage Account are deployed."
  type        = string
}

variable "container_name" {
  description = "Name of the Blob Container storing .tfstate files."
  type        = string
  default     = "tfstate"
}

variable "replication_type" {
  description = "Storage Account replication tier (LRS, ZRS, GRS, GZRS)."
  type        = string
  default     = "ZRS"
}

variable "soft_delete_days" {
  description = "Retention period in days for Blob and Container soft delete."
  type        = number
  default     = 30
}

variable "enable_resource_lock" {
  description = "Whether to attach a CanNotDelete management lock to the Resource Group."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
