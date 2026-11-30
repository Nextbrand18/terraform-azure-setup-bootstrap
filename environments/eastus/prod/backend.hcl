# ==============================================================================
# REMOTE BACKEND POINTER: EASTUS / PROD
# ==============================================================================

resource_group_name  = "rg-tfstate-prod-eus-01"
storage_account_name = "stacmetfeusprod01"
container_name       = "tfstate"
key                  = "eastus/prod/workload.tfstate"
use_azuread_auth     = true
