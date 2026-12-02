module "backend" {
  source = "../modules/azurerm-backend"
  resource_group_name           = var.state_resource_group_name
  location                      = var.location
  storage_account_name          = var.state_storage_account_name
  container_name                = var.container_name
  replication_type              = var.replication_type
  soft_delete_days              = var.soft_delete_days
  enable_resource_lock          = var.enable_resource_lock
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
}
