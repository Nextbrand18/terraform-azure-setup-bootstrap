# ==============================================================================
# WORKLOAD CONFIGURATION: EASTUS / PROD
# ==============================================================================

subscription_id = "00000000-0000-0000-0000-000000000003"
environment     = "prod"
location        = "eastus"

default_tags = {
  CostCenter = "ENG-PROD-US-001"
  Compliance = "SOC2"
}

resource_groups = {
  "rg-app-prod-eus-01" = {
    tags = { Tier = "Production-App-US" }
  }
}

vnets = {
  "vnet-prod-eus-01" = {
    resource_group_key = "rg-app-prod-eus-01"
    address_space      = ["10.30.0.0/16"]
    enable_nat_gateway = true
    subnets = {
      "snet-app-01" = {
        address_prefixes  = ["10.30.1.0/24"]
        service_endpoints = ["Microsoft.Storage", "Microsoft.KeyVault"]
        attach_nat        = true
      }
    }
  }
}

virtual_machines = {}
