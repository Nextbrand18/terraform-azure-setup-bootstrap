module "backend" {
  source = "../modules/azurerm-backend"

  resource_group_name           = var.state_resource_group_name
  location                      = var.location
  storage_account_name          = var.state_storage_account_name
  containers                    = var.containers
  replication_type              = var.replication_type
  shared_access_key_enabled     = var.shared_access_key_enabled
  soft_delete_days              = var.soft_delete_days
  enable_resource_lock          = var.enable_resource_lock
  public_network_access_enabled = var.public_network_access_enabled
  private_endpoint_enabled      = var.private_endpoint_enabled
  private_endpoint_subnet_id    = var.private_endpoint_subnet_id
  private_dns_zone_ids          = var.private_dns_zone_ids
  tags                          = var.tags
}
