# ==============================================================================
# BOOTSTRAP CONFIGURATION VALUES (AZURE)
# ==============================================================================
# To onboard a new Region or Environment later:
#   1. Add a new entry to the `backends` map below.
#   2. Run the Bootstrap GitHub Action workflow (action = apply).
#   3. Create the matching `environments/<region>/<env>/backend.hcl` and `terraform.tfvars`.

org_prefix  = "acme"
github_org  = "your-github-org"
github_repo = "enterprise-terraform-azure"

management_subscription_id = "00000000-0000-0000-0000-000000000001"
management_location        = "uksouth"
management_region_short    = "uks"

subscription_ids = {
  dev  = "00000000-0000-0000-0000-000000000002"
  prod = "00000000-0000-0000-0000-000000000003"
}

backends = {
  "uksouth-dev" = {
    environment          = "dev"
    location             = "uksouth"
    region_short         = "uks"
    replication_type     = "LRS"
    soft_delete_days     = 14
    enable_resource_lock = true
  }
  "uksouth-prod" = {
    environment          = "prod"
    location             = "uksouth"
    region_short         = "uks"
    replication_type     = "ZRS"
    soft_delete_days     = 30
    enable_resource_lock = true
  }
  "eastus-prod" = {
    environment          = "prod"
    location             = "eastus"
    region_short         = "eus"
    replication_type     = "ZRS"
    soft_delete_days     = 30
    enable_resource_lock = true
  }
}
