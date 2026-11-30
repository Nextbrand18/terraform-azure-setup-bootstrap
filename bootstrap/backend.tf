# FIRST RUN: leave this backend block commented out. The bootstrap stack must
# create the storage account before Terraform can use it as a backend.
#
# AFTER the first successful local apply, uncomment this block and run the
# one-time migration command documented in README.md:
#
# terraform init -migrate-state -backend-config="resource_group_name=..." \
#   -backend-config="storage_account_name=..." \
#   -backend-config="container_name=tfstate" \
#   -backend-config="key=bootstrap/platform.tfstate"
#
# terraform {
#   backend "azurerm" {
#     use_azuread_auth = true
#   }
# }
