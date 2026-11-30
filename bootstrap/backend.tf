# ==============================================================================
# BOOTSTRAP SELF-HOSTED REMOTE BACKEND (AZURE BLOB STORAGE)
# ==============================================================================
# PHASE 1 (Day 1 Initial Run):
#   Keep the `backend "azurerm"` block below commented out. Run `terraform init`
#   and `terraform apply` locally so Terraform creates the Management Storage
#   Account and all workload Storage Accounts using a temporary local state file.
#
# PHASE 2 (State Migration):
#   Uncomment the `backend "azurerm"` block below, update the storage_account_name
#   to match your newly created management storage account, and run:
#     terraform init -migrate-state
#   Terraform will upload your local state into Azure Blob Storage and delete
#   the local copy. Azure Blob Storage provides native state locking via leases.

/*
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-mgmt-uks-01"
    storage_account_name = "sttfstatemgmtuks01" # Must match created management storage account
    container_name       = "tfstate"
    key                  = "bootstrap/terraform.tfstate"
    use_azuread_auth     = true # Enterprise best practice: Authenticate via Entra ID, no SAS/access keys
  }
}
*/
