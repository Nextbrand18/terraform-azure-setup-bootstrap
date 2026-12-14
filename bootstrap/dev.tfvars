location                      = "uksouth"
state_resource_group_name     = "rg-tfstate-core-dev"
state_storage_account_name    = "sttfstdevcore001"
containers                    = ["bootstrap", "workloads"]
#containers                    = ["bootstrap", "platform", "connectivity", "identity", "app-payments"]
replication_type              = "LRS"
shared_access_key_enabled     = false # Initial creation only; disable after Blob RBAC and state migration.
soft_delete_days              = 7
enable_resource_lock          = false
public_network_access_enabled = true
private_endpoint_enabled      = false
private_endpoint_subnet_id    = null
private_dns_zone_ids          = []

tags = {
  ManagedBy   = "Terraform"
  Purpose     = "Terraform remote state"
  Owner       = "Platform"
  Environment = "dev"
}
