# ==============================================================================
# ENTRA ID (AZURE AD) OIDC FEDERATION & SCOPED RBAC ROLES
# ==============================================================================
# Configures passwordless OpenID Connect (OIDC) authentication between GitHub
# Actions and Azure Entra ID—eliminating long-lived client secrets.
#
# Creates:
#   1. A dedicated Entra App Registration & Service Principal per environment.
#   2. Federated Identity Credentials trusting GitHub Actions OIDC tokens.
#   3. Least-privilege RBAC assignments:
#      - `Storage Blob Data Contributor` scoped strictly to that environment's
#        state Storage Account(s) (cannot delete the Storage Account itself).
#      - `Contributor` on the target Subscription to deploy workloads.

locals {
  # Combine dev and prod backend outputs into a unified map keyed by backend key
  all_workload_backends = merge(module.dev_backends, module.prod_backends)
}

# 1. Entra ID Application Registration per Environment (e.g., dev, prod)
resource "azuread_application" "github_workload" {
  for_each     = var.subscription_ids
  display_name = "sp-github-terraform-${var.github_repo}-${each.key}"
}

resource "azuread_service_principal" "github_workload" {
  for_each  = azuread_application.github_workload
  client_id = each.value.client_id
}

# 2. Federated Identity Credential trusting GitHub Actions OIDC
#    Note: Uses GitHub Environment subject claim (`environment:<env>`) so GitHub
#    Environment protection rules (approvals, branch restrictions) enforce security.
resource "azuread_application_federated_identity_credential" "github_env" {
  for_each       = azuread_application.github_workload
  application_id = each.value.id
  display_name   = "github-actions-env-${each.key}"
  description    = "GitHub Actions OIDC trust for environment: ${each.key}"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_org}/${var.github_repo}:environment:${each.key}"
}

# Also allow main branch runs for non-environment-scoped plans if needed
resource "azuread_application_federated_identity_credential" "github_main" {
  for_each       = azuread_application.github_workload
  application_id = each.value.id
  display_name   = "github-actions-main-${each.key}"
  description    = "GitHub Actions OIDC trust for main branch (${each.key})"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/main"
}

# 3. RBAC: Grant `Storage Blob Data Contributor` on each regional Storage Account
#    to the corresponding environment's Service Principal.
resource "azurerm_role_assignment" "state_blob_contributor" {
  for_each = var.backends

  scope                = local.all_workload_backends[each.key].storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.github_workload[each.value.environment].object_id
}

# 4. RBAC: Grant `Contributor` on the target Azure Subscription so the CI/CD
#    pipeline can provision workload Resource Groups, VNets, VMs, etc.
resource "azurerm_role_assignment" "dev_subscription_contributor" {
  provider             = azurerm.dev
  scope                = "/subscriptions/${var.subscription_ids["dev"]}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.github_workload["dev"].object_id
}

resource "azurerm_role_assignment" "prod_subscription_contributor" {
  provider             = azurerm.prod
  scope                = "/subscriptions/${var.subscription_ids["prod"]}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.github_workload["prod"].object_id
}

# 5. Bootstrap CI/CD Identity (For running bootstrap.yml via GitHub Actions)
resource "azuread_application" "github_bootstrap" {
  display_name = "sp-github-terraform-${var.github_repo}-bootstrap"
}

resource "azuread_service_principal" "github_bootstrap" {
  client_id = azuread_application.github_bootstrap.client_id
}

resource "azuread_application_federated_identity_credential" "github_bootstrap_env" {
  application_id = azuread_application.github_bootstrap.id
  display_name   = "github-actions-bootstrap"
  description    = "GitHub Actions OIDC trust for bootstrap environment"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_org}/${var.github_repo}:environment:bootstrap"
}

resource "azurerm_role_assignment" "bootstrap_mgmt_state" {
  scope                = module.management_backend.storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.github_bootstrap.object_id
}
