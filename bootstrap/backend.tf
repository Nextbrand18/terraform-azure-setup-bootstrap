# The first-run GitHub workflow deliberately uses local state because the
# central Storage Account and resource group do not exist yet.
#
# After the first apply, bootstrap-state-migrate.yml generates a temporary
# azurerm backend configuration in the runner and migrates this local state to
# tfstate/bootstrap/platform.tfstate. The file is not committed because the
# first-run and post-migration workflows need different init sequences.
#
# For local manual migration, create a temporary backend block with:
# terraform {
#   backend "azurerm" {
#     use_azuread_auth = true
#   }
# }
# then run terraform init -migrate-state with the backend config values.
