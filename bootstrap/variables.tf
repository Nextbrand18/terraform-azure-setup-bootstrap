variable "subscription_id" {
  type = string
}
variable "location" {
  type    = string
  default = "uksouth"
}
variable "state_resource_group_name" {
  type = string
}
variable "state_storage_account_name" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.state_storage_account_name))
    error_message = "Storage account name must be 3-24 lowercase alphanumeric characters."
  }
}
variable "workload_resource_groups" {
  type = map(object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  }))
}
variable "tags" {
  type    = map(string)
  default = {}
}
