# ==============================================================================
# REMOTE BACKEND POINTER: UKSOUTH / PROD
# ==============================================================================

resource_group_name  = "rg-tfstate-prod-uks-01"
storage_account_name = "stacmetfuksprod01"
container_name       = "tfstate"
key                  = "uksouth/prod/workload.tfstate"
use_azuread_auth     = true
