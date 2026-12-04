location                      = "uksouth"
state_resource_group_name     = "rg-tfstate-subid-preprod"
state_storage_account_name    = "sttfstpreprodrep"
containers                    = ["bootstrap", "platform", "connectivity", "identity", "app-payments"]
replication_type              = "ZRS"
soft_delete_days              = 30
enable_resource_lock          = true
public_network_access_enabled = true
private_endpoint_enabled      = false
private_endpoint_subnet_id    = null
private_dns_zone_ids          = []

tags = {
  ManagedBy   = "Terraform"
  Purpose     = "Terraform remote state"
  Owner       = "Platform"
  Environment = "preprod"
}
