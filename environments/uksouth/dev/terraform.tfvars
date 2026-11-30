subscription_id = "00000000-0000-0000-0000-000000000000"
location = "uksouth"
environment = "dev"
resource_group_name = "rg-app-uksouth-dev"
vnet = {
  name = "vnet-app-uksouth-dev"
  address_space = ["10.20.0.0/16"]
  subnets = {
    workload = { address_prefixes = ["10.20.1.0/24"], service_endpoints = ["Microsoft.Storage"] }
  }
}
vm = {
  enabled = true
  name = "vm-app-uksouth-dev-01"
  size = "Standard_B2s"
  subnet_name = "workload"
  admin_username = "azureadmin"
  admin_ssh_public_key = "REPLACE_WITH_PUBLIC_SSH_KEY"
}
default_tags = { Owner = "Platform", CostCentre = "IT", DataClass = "Internal" }
