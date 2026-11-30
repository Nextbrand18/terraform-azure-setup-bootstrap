# ==============================================================================
# BOOTSTRAP OUTPUTS (AZURE)
# ==============================================================================
# Outputs the generated Storage Account names, Resource Groups, and Entra Client IDs
# needed to populate `backend.hcl` and GitHub Secrets/Variables.

data "azurerm_client_config" "current" {}

output "tenant_id" {
  description = "Azure Entra ID Tenant ID (Add as GitHub Secret/Var: AZURE_TENANT_ID)."
  value       = data.azurerm_client_config.current.tenant_id
}

output "management_backend" {
  description = "Details of the central Management backend for bootstrap/backend.tf."
  value = {
    resource_group_name  = module.management_backend.resource_group_name
    storage_account_name = module.management_backend.storage_account_name
    container_name       = module.management_backend.container_name
  }
}

output "workload_backends" {
  description = "Map of provisioned regional/environment Storage Accounts for environments/*/*/backend.hcl."
  value = {
    for k, mod in merge(module.dev_backends, module.prod_backends) : k => {
      resource_group_name  = mod.resource_group_name
      storage_account_name = mod.storage_account_name
      container_name       = mod.container_name
    }
  }
}

output "github_oidc_client_ids" {
  description = "Entra App Registration Client IDs per environment (Set as GitHub Environment Variable AZURE_CLIENT_ID)."
  value = merge(
    { for env, app in azuread_application.github_workload : env => app.client_id },
    { bootstrap = azuread_application.github_bootstrap.client_id }
  )
}
