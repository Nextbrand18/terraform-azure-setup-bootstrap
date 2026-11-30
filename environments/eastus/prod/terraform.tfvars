subscription_id = "00000000-0000-0000-0000-000000000000"
location = "eastus"
environment = "prod"
resource_group_name = "rg-app-eastus-prod"
vnet = {
  name = "vnet-app-eastus-prod"
  address_space = ["10.40.0.0/16"]
  subnets = {
    workload = { address_prefixes = ["10.40.1.0/24"], service_endpoints = ["Microsoft.Storage"] }
  }
}
vm = {
  enabled = true
  name = "vm-app-eastus-prod-01"
  size = "Standard_D2s_v5"
  subnet_name = "workload"
  admin_username = "azureadmin"
  admin_ssh_public_key = "REPLACE_WITH_PUBLIC_SSH_KEY"
}
default_tags = { Owner = "Platform", CostCentre = "IT", DataClass = "Confidential" }
