# ==============================================================================
# BOOTSTRAP INPUT VARIABLES (AZURE)
# ==============================================================================

variable "org_prefix" {
  description = "Short alphanumeric prefix (3-6 chars, lowercase) used to build globally unique Storage Account names (max 24 chars)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,6}$", var.org_prefix))
    error_message = "org_prefix must be 2-6 lowercase alphanumeric characters."
  }
}

variable "github_org" {
  description = "GitHub organization or username owning the infrastructure repository."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (without owner) authorized to authenticate via Entra ID OIDC."
  type        = string
}

variable "management_subscription_id" {
  description = "Azure Subscription ID for the central Management / Platform subscription."
  type        = string
}

variable "management_location" {
  description = "Primary Azure region for the central Management bootstrap backend (e.g., uksouth)."
  type        = string
  default     = "uksouth"
}

variable "management_region_short" {
  description = "Short alphanumeric code for the management region (e.g., uks for uksouth)."
  type        = string
  default     = "uks"
}

variable "subscription_ids" {
  description = "Map of environment names to their dedicated Azure Subscription IDs."
  type        = map(string)
}

variable "backends" {
  description = "Map of isolated remote backends to provision per Region and Environment."
  type = map(object({
    environment       = string # Must match a key in var.subscription_ids (e.g., dev, prod)
    location          = string # Full Azure region name (e.g., uksouth, eastus)
    region_short      = string # Short region code for 24-char Storage Account naming (e.g., uks, eus)
    replication_type  = optional(string, "ZRS") # ZRS or GRS recommended for production state
    soft_delete_days  = optional(number, 30)
    enable_resource_lock = optional(bool, true)
  }))
}

variable "default_tags" {
  description = "Standard governance tags applied to all bootstrap resources."
  type        = map(string)
  default = {
    ManagedBy = "Terraform-Bootstrap"
    Layer     = "State-Management"
  }
}
