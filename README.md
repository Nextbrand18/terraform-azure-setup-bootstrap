# Azure Terraform platform bootstrap

Terraform code for provisioning Azure resource groups, VNets, subnets and Linux VMs across environment/region combinations.

## Environment layout

The environment configuration follows:

```text
environments/
├── dev/
│   └── uksouth/
│       ├── backend.hcl
│       └── terraform.tfvars
├── preprod/
│   └── uksouth/
│       ├── backend.hcl
│       └── terraform.tfvars
└── prod/
    ├── uksouth/
    │   ├── backend.hcl
    │   └── terraform.tfvars
    └── eastus/
        ├── backend.hcl
        └── terraform.tfvars
```

Each environment/region directory is an independent Terraform state. Add another region by creating a directory under the appropriate environment.

## Configuration principles

- Do not put `subscription_id` in any `.tfvars` file. The subscription is selected by the deployment identity/context using `ARM_SUBSCRIPTION_ID` or the Azure CLI context.
- GitHub Actions uses the environment-scoped `AZURE_SUBSCRIPTION_ID` variable for `azure/login`; this is identity/deployment configuration, not Terraform workload input.
- Resource groups are declared in the `resource_groups` map in each environment's `terraform.tfvars`. The map key is the stable logical reference used by dependent resources.
- A VNet or VM selects its resource group using `resource_group_key`. Its Azure location and resource-group name are resolved from the created resource group. Do not repeat the location in VNet/VM definitions.
- VNet and VM maps use stable logical keys so resources can refer to one another without hard-coded resource IDs.
- Each environment/region has a unique backend state key.

Example:

```hcl
resource_groups = {
  application = {
    name     = "rg-application-prod-uksouth"
    location = "uksouth"
  }
}

vnets = {
  application = {
    name               = "vnet-application-prod-uksouth"
    resource_group_key = "application"
    address_space      = ["10.40.0.0/16"]
    subnets = {
      workload = {
        address_prefixes = ["10.40.1.0/24"]
      }
    }
  }
}

linux_vms = {
  app01 = {
    name                 = "vm-app-prod-uksouth-01"
    resource_group_key   = "application"
    vnet_key             = "application"
    subnet_key           = "workload"
    admin_ssh_public_key = "REPLACE_WITH_PUBLIC_SSH_KEY"
  }
}
```

The VM obtains its location from `resource_groups.application.location` through the Terraform resource reference chain.

## Bootstrap and authentication

The bootstrap stack creates the remote state storage and the initial resource groups. It intentionally uses local state initially because it creates the remote backend itself. Set the target subscription in the execution context:

```bash
export ARM_SUBSCRIPTION_ID="<target-subscription-guid>"
az login
az account set --subscription "$ARM_SUBSCRIPTION_ID"
cd bootstrap
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

For GitHub Actions, configure GitHub Environments named `dev-uksouth`, `preprod-uksouth`, `prod-uksouth`, and `prod-eastus`. Add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` as environment variables. Create a federated credential for each environment with subject:

`repo:<OWNER>/<REPO>:environment:<GITHUB_ENVIRONMENT_NAME>`

Use protected deployment branches and required reviewers for production environments. Do not retain a branch-wide production federated credential.

The bootstrap process is privileged and separate from routine workload deployment. Do not grant routine deployment identities permission to create Entra applications, federated credentials, or role assignments. Scope workload permissions to the resource groups they manage; use a separately governed role-assignment process where needed.

## State security

The state account uses Azure AD/OAuth authentication, disables shared-key access, enforces HTTPS/TLS 1.2+, enables blob versioning and soft delete, and has a deletion lock. Restrict network access after the GitHub runner has a supported private endpoint/private DNS or approved network path. Add storage diagnostics, alerting and tested state recovery.

## Workflows

- `.github/workflows/validate.yml`: formatting, init/validate, TFLint and Checkov.
- `.github/workflows/deploy.yml`: manual environment/region selection, OIDC login, plan and optional apply of the saved plan.

The deployment workflow expects the selected GitHub Environment to contain the matching Azure identity variables. Configure the subscription assignment correctly for each environment/region.

## Production readiness checklist

- Generate and commit provider lock files for both Terraform roots: `terraform providers lock -platform=linux_amd64`.
- Review/pin all third-party GitHub Actions to full commit SHAs.
- Replace example SSH public keys and all example resource names.
- Configure Azure Policy, management group governance, central connectivity, DNS, firewall, diagnostics, Defender for Cloud, AMA/DCR/Log Analytics, backup and private endpoints as required by your landing-zone architecture.
- Run plan review in dev, then preprod, before production.
- Confirm VM image versions, SKU availability, Trusted Launch and host encryption support in each selected region.

This repository is a workload provisioning foundation, not a complete Azure Landing Zone. Management groups, subscription vending, hub connectivity, central DNS/firewall, platform monitoring and disaster recovery remain platform-level responsibilities.
