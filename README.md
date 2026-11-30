# Azure Terraform platform bootstrap

Terraform code for provisioning Azure resource groups, VNets, subnets and Linux VMs across environment/region combinations.

## Environment layout

```text
environments/
├── dev/uksouth/
├── preprod/uksouth/
└── prod/
    ├── uksouth/
    └── eastus/
```

Each environment/region directory contains its own `backend.hcl` and `terraform.tfvars`, and maps to an independent Terraform state. Add another region by creating a directory under the required environment.

## Configuration model

- Do not put `subscription_id` in Terraform `.tfvars`. Select the subscription through `ARM_SUBSCRIPTION_ID` or the authenticated Azure CLI context. GitHub Actions sets this from its protected environment variable after OIDC login.
- Resource groups are declared as keys in the `resource_groups` map. The key is the actual Azure resource-group name; the value contains its location and optional tags.
- Dependent resources use `resource_group_key` to refer to that key. Terraform resolves both the resource-group name and location from the resource group resource. Do not repeat location on VNets or VMs.
- VNets and VMs are also maps with stable logical keys, so resources can refer to each other without hard-coded Azure resource IDs.
- Each environment/region has a unique backend state key.

Example:

```hcl
resource_groups = {
  "rg-application-prod-uksouth" = {
    location = "uksouth"
    tags     = { Workload = "application" }
  }
}

vnets = {
  application = {
    name               = "vnet-application-prod-uksouth"
    resource_group_key = "rg-application-prod-uksouth"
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
    resource_group_key   = "rg-application-prod-uksouth"
    vnet_key             = "application"
    subnet_key           = "workload"
    admin_ssh_public_key = "REPLACE_WITH_PUBLIC_SSH_KEY"
  }
}
```

The VNet and VM location is derived from the referenced resource group, equivalent to `azurerm_resource_group.this["rg-application-prod-uksouth"].location`.

## Bootstrap and authentication

The bootstrap stack creates the remote state storage and initial resource groups. It intentionally starts with local state because it creates the remote backend itself. Select the subscription in the execution context:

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

Configure GitHub Environments named `dev-uksouth`, `preprod-uksouth`, `prod-uksouth`, and `prod-eastus`. Add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` as protected environment variables. Create an environment-specific Entra federated credential with subject `repo:<OWNER>/<REPO>:environment:<GITHUB_ENVIRONMENT_NAME>`. Configure production required reviewers and deployment branch restrictions. Do not use a branch-wide production federated credential.

Bootstrap identity administration is privileged and separate from routine workload deployment. Do not grant routine workload identities permissions to create Entra applications, federated credentials or role assignments. Scope deployment permissions to the resource groups they manage; manage RBAC assignments through a separate governed process.

## State security

The state account uses Azure AD/OAuth authentication, disables shared-key access, enforces HTTPS/TLS 1.2+, enables blob versioning and soft delete, and has a deletion lock. Restrict storage network access after the runner has a supported private endpoint/private DNS or approved network path. Add storage diagnostics, alerting and tested state recovery.

## Workflows

- `.github/workflows/validate.yml`: formatting, init/validate, TFLint and Checkov.
- `.github/workflows/deploy.yml`: manual environment/region selection, OIDC login, plan and optional apply of the saved plan.

Before use, replace example storage/resource names and SSH public keys. Generate and commit provider lock files for both Terraform roots. Confirm SKU, image version, Trusted Launch and host encryption availability in the target region. Run dev and preprod plans before production.
