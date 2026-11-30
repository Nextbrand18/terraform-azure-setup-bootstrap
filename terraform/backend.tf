# ==============================================================================
# WORKLOAD ROOT MODULE - PARTIAL REMOTE BACKEND (AZURE)
# ==============================================================================
# Declares the `azurerm` backend driver while keeping environment-specific
# values out of code. Values are injected dynamically via CLI during CI/CD:
#   terraform init -backend-config=../environments/<region>/<env>/backend.hcl

terraform {
  backend "azurerm" {}
}
