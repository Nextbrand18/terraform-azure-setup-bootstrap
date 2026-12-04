output "state_resource_group_name" {
  description = "Resource group containing this environment's state Storage Account."
  value       = module.backend.resource_group_name
}

output "state_storage_account_name" {
  description = "Storage Account dedicated to this environment's Terraform state."
  value       = module.backend.storage_account_name
}

output "state_storage_account_id" {
  value = module.backend.storage_account_id
}

output "state_container_names" {
  description = "Private Blob containers provisioned for bootstrap and workload state."
  value       = module.backend.container_names
}
