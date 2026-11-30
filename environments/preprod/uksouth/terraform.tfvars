environment = "preprod"
region      = "uksouth"

resource_groups = {
  app = {
    name     = "rg-app-preprod-uksouth"
    location = "uksouth"
    tags     = { Workload = "app" }
  }
  monitoring = {
    name     = "rg-monitoring-preprod-uksouth"
    location = "uksouth"
    tags     = { Workload = "monitoring" }
  }
}

vnets = {
  app = {
    name              = "vnet-app-preprod-uksouth"
    resource_group_key = "app"
    address_space     = ["10.30.0.0/16"]
    subnets = {
      workload = {
        address_prefixes  = ["10.30.1.0/24"]
        service_endpoints = ["Microsoft.Storage"]
      }
    }
  }
}

linux_vms = {
  app01 = {
    name                 = "vm-app-preprod-uksouth-01"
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
