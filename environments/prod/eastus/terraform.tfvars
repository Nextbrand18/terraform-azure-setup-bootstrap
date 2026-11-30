environment = "prod"
region      = "eastus"

resource_groups = {
  app = {
    name     = "rg-app-prod-eastus"
    location = "eastus"
    tags     = { Workload = "app" }
  }
  monitoring = {
    name     = "rg-monitoring-prod-eastus"
    location = "eastus"
    tags     = { Workload = "monitoring" }
  }
}

vnets = {
  app = {
    name              = "vnet-app-prod-eastus"
    resource_group_key = "app"
    address_space     = ["10.50.0.0/16"]
    subnets = {
      workload = {
        address_prefixes  = ["10.50.1.0/24"]
        service_endpoints = ["Microsoft.Storage"]
      }
    }
  }
}

linux_vms = {
  app01 = {
    name                 = "vm-app-prod-eastus-01"
    resource_group_key   = "app"
    vnet_key             = "app"
    subnet_key           = "workload"
    size                 = "Standard_D2s_v5"
    admin_ssh_public_key = "REPLACE_WITH_PUBLIC_SSH_KEY"
  }
}

default_tags = {
  Owner      = "Platform"
  CostCentre = "IT"
  DataClass  = "Confidential"
}
