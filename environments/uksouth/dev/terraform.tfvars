# ==============================================================================
# WORKLOAD CONFIGURATION: UKSOUTH / DEV
# ==============================================================================

subscription_id = "00000000-0000-0000-0000-000000000002"
environment     = "dev"
location        = "uksouth"

default_tags = {
  CostCenter = "ENG-DEV-001"
  Owner      = "Platform-Team"
}

resource_groups = {
  "rg-app-dev-uks-01" = {
    tags = { Tier = "Application" }
  }
}

vnets = {
  "vnet-dev-uks-01" = {
    resource_group_key = "rg-app-dev-uks-01"
    address_space      = ["10.10.0.0/16"]
    enable_nat_gateway = false
    subnets = {
      "snet-app-01" = {
        address_prefixes  = ["10.10.1.0/24"]
        service_endpoints = ["Microsoft.Storage", "Microsoft.KeyVault"]
      }
      "snet-data-01" = {
        address_prefixes = ["10.10.2.0/24"]
      }
    }
  }
}

virtual_machines = {
  "vm-web-dev-uks-01" = {
    resource_group_key   = "rg-app-dev-uks-01"
    vnet_key           = "vnet-dev-uks-01"
    subnet_name          = "snet-app-01"
    vm_size              = "Standard_B2s"
    admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl dev-ops@acme.com"
    os_disk_type         = "StandardSSD_LRS"
    nsg_rules = {
      "AllowHTTPSInbound" = {
        priority               = 100
        protocol               = "Tcp"
        destination_port_range = "443"
        source_address_prefix  = "10.10.0.0/16"
      }
    }
  }
}
