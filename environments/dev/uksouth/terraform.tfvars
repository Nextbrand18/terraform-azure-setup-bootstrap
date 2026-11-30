environment = "dev"
region      = "uksouth"

resource_groups = {
  "rg-app-dev-uksouth" = {
    location = "uksouth"
    tags     = { Workload = "app" }
  }
  "rg-monitoring-dev-uksouth" = {
    location = "uksouth"
    tags     = { Workload = "monitoring" }
  }
}

vnets = {
  app = {
    name               = "vnet-app-dev-uksouth"
    resource_group_key = "rg-app-dev-uksouth"
    address_space      = ["10.20.0.0/16"]
    subnets = {
      workload = {
        address_prefixes  = ["10.20.1.0/24"]
        service_endpoints = ["Microsoft.Storage"]
      }
    }
  }
}

linux_vms = {
  app01 = {
    name                 = "vm-app-dev-uksouth-01"
    resource_group_key   = "rg-app-dev-uksouth"
    vnet_key             = "app"
    subnet_key           = "workload"
    size                 = "Standard_B2s"
    admin_ssh_public_key = "REPLACE_WITH_PUBLIC_SSH_KEY"
  }
}

default_tags = {
  Owner      = "Platform"
  CostCentre = "IT"
  DataClass  = "Internal"
}
