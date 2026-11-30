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
variable "container_name" {
  type    = string
  default = "tfstate"
}
variable "replication_type" {
  type    = string
  default = "ZRS"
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
  description = "Keep enabled until the runner has private endpoint connectivity."
  type        = bool
  default     = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
