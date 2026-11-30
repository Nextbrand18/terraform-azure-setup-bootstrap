# ==============================================================================
# MODULE: AZURERM REMOTE BACKEND - OUTPUTS
# ==============================================================================

output "resource_group_name" {
  description = "Name of the Resource Group hosting the state Storage Account."
  value       = azurerm_resource_group.state.name
}

output "storage_account_id" {
  description = "Resource ID of the Storage Account (used for RBAC role assignments)."
  value       = azurerm_storage_account.state.id
}

output "storage_account_name" {
  description = "Name of the Storage Account."
  value       = azurerm_storage_account.state.name
}

output "container_name" {
  description = "Name of the Blob Container."
  value       = azurerm_storage_container.tfstate.name
}
