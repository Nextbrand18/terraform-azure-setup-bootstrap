# ==============================================================================
# WORKLOAD CONFIGURATION: UKSOUTH / PROD
# ==============================================================================

subscription_id = "00000000-0000-0000-0000-000000000003"
environment     = "prod"
location        = "uksouth"

default_tags = {
  CostCenter = "ENG-PROD-001"
  Compliance = "SOC2"
}

resource_groups = {
  "rg-app-prod-uks-01" = {
    tags = { Tier = "Production-App" }
  }
}

vnets = {
  "vnet-prod-uks-01" = {
    resource_group_key = "rg-app-prod-uks-01"
    address_space      = ["10.20.0.0/16"]
    enable_nat_gateway = true
    subnets = {
      "snet-app-01" = {
        address_prefixes  = ["10.20.1.0/24"]
        service_endpoints = ["Microsoft.Storage", "Microsoft.KeyVault"]
        attach_nat        = true
      }
      "snet-data-01" = {
        address_prefixes = ["10.20.2.0/24"]
      }
    }
  }
}

virtual_machines = {
  "vm-web-prod-uks-01" = {
    resource_group_key   = "rg-app-prod-uks-01"
    vnet_key           = "vnet-prod-uks-01"
    subnet_name          = "snet-app-01"
    vm_size              = "Standard_D2s_v5"
    admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl prod-ops@acme.com"
    os_disk_type         = "Premium_LRS"
    os_disk_size_gb      = 64
    nsg_rules = {
      "AllowHTTPSInbound" = {
        priority               = 100
        protocol               = "Tcp"
        destination_port_range = "443"
        source_address_prefix  = "10.20.0.0/16"
      }
    }
  }
}
