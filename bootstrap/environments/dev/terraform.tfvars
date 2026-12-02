location                      = "uksouth"
state_resource_group_name     = "rg-tfstate-dev"
state_storage_account_name    = "sttfstatedevreplace"
container_name                = "tfstate"
replication_type              = "ZRS"
soft_delete_days              = 30
enable_resource_lock          = true
public_network_access_enabled = true
tags = {
  ManagedBy   = "Terraform"
  Purpose     = "Terraform remote state"
  Owner       = "Platform"
  Environment = "dev"
}
