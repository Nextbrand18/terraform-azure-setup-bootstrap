# ==============================================================================
# REMOTE BACKEND POINTER: UKSOUTH / DEV
# ==============================================================================
# Points to the isolated Dev Storage Account created by `bootstrap/`.
# Uses Entra ID authentication (`use_azuread_auth = true`)—zero storage keys.

resource_group_name  = "rg-tfstate-dev-uks-01"
storage_account_name = "stacmetfuksdev01"
container_name       = "tfstate"
key                  = "uksouth/dev/workload.tfstate"
use_azuread_auth     = true
