output "state_resource_group_name" {
  description = "Resource group containing the central state storage account."
  value       = module.backend.resource_group_name
}

output "state_storage_account_name" {
  description = "Central storage account used by all Terraform roots/environments."
  value       = module.backend.storage_account_name
}

output "state_storage_account_id" {
  value = module.backend.storage_account_id
}

output "state_container_name" {
  value = module.backend.container_name
}
