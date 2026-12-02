# Initial backend deployment uses local state because this environment's
# Storage Account and resource group do not exist yet.
# bootstrap-state-migrate.yml generates a temporary azurerm backend block on
# the runner and migrates local state to bootstrap/backend.tfstate.
