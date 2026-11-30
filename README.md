# Azure Terraform platform bootstrap

This repository deploys Azure resource groups, virtual networks, subnets and Linux virtual machines. It uses **one central Azure Storage Account and one private Blob container for all Terraform state files**. Each environment/region has a different blob name (state key), so its state remains independent.

> **Important:** The state storage account's region is only where the state is stored. It does not determine the region where workloads are deployed. For example, the state account can be in UK South while a production workload is deployed in East US.

## 1. Repository layout

```text
.
├── bootstrap/                  # Creates the central state storage account (first run: local state)
├── modules/
│   ├── azurerm-backend/        # Reusable central state-storage implementation
│   ├── azurerm-vnet/
│   └── azurerm-linux-vm/
├── terraform/                  # Reusable workload Terraform root
├── environments/
│   ├── dev/uksouth/
│   ├── preprod/uksouth/
│   └── prod/
│       ├── uksouth/
│       └── eastus/
└── .github/workflows/
    ├── deploy.yml              # Manual plan/apply workflow
    └── validate.yml            # Manual static validation workflow
```

The `azurerm-backend` module is called by `bootstrap/main.tf`. It is the single implementation that creates the state resource group, storage account, private container, data protection and deletion lock. The bootstrap root does not create workload resource groups.

## 2. State design: one account, separate state blobs

The bootstrap creates one central account (the example uses UK South) and one container named `tfstate`. Every Terraform root/environment/region uses a unique key:

| Terraform deployment | Storage account | Container | Blob key |
|---|---|---|---|
| Bootstrap | Same central account | tfstate | `bootstrap/platform.tfstate` |
| Dev / UK South | Same central account | tfstate | `dev/uksouth.tfstate` |
| Pre-prod / UK South | Same central account | tfstate | `preprod/uksouth.tfstate` |
| Prod / UK South | Same central account | tfstate | `prod/uksouth.tfstate` |
| Prod / East US | Same central account | tfstate | `prod/eastus.tfstate` |

Do not create a new storage account just because you add an environment or region. Add a new environment directory and a unique `key`. Separate storage accounts can be introduced later if isolation, regulatory or recovery requirements demand them.

## 3. Prerequisites

Before starting, make sure you have:

1. An Azure subscription and permission to create a resource group, storage account, Blob container and management lock.
2. Azure CLI installed locally and a working account: `az login`.
3. Terraform CLI 1.9.8 (or a compatible version satisfying the root configuration).
4. Git and access to this GitHub repository.
5. A globally unique storage account name: 3-24 lowercase letters/numbers only. Replace `sttfstateREPLACEUNIQUE` everywhere with the same chosen name.
6. A decision on the central state account's Azure region and replication SKU. The example uses UK South and ZRS; confirm the SKU is available for your chosen region.

The workload examples use placeholder SSH public keys. Replace `REPLACE_WITH_PUBLIC_SSH_KEY` in the environment tfvars files before deploying VMs. Use a public key only; never commit a private SSH key.

## 4. First-time bootstrap: create the state storage

This is a one-time operation. Terraform cannot use an Azure Storage backend before that storage account exists, so the bootstrap stack starts with local state.

### Step 4.1 — Select the subscription

In a terminal:

```bash
az login
az account list --output table
az account set --subscription "<SUBSCRIPTION_ID>"
az account show --output table
```

Make sure the displayed subscription is the one that should own the central state storage account. If you use a dedicated platform/management subscription, select it here.

### Step 4.2 — Create your bootstrap variables file

From the repository root:

```bash
cp bootstrap/terraform.tfvars.example bootstrap/terraform.tfvars
```

On Windows PowerShell, use:

```powershell
Copy-Item bootstrap/terraform.tfvars.example bootstrap/terraform.tfvars
```

Edit `bootstrap/terraform.tfvars`. At minimum, change `state_storage_account_name` to a globally unique name. The storage account location is the central state location; it does not need to match every workload region.

The real `terraform.tfvars` file is ignored by Git. Do not commit credentials or secrets.

### Step 4.3 — Initialise and create the backend

```bash
cd bootstrap
terraform init
terraform fmt -check
terraform validate
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
```

Read the plan before applying. It should create only the central state resource group, storage account, private container and deletion lock. It must not create application resource groups, VNets or VMs.

If the storage account name is already taken, choose another name in `bootstrap/terraform.tfvars` and run plan/apply again.

### Step 4.4 — Move the bootstrap state into the new remote backend

After Step 4.3 succeeds, the storage account exists. Now open `bootstrap/backend.tf` and uncomment the `terraform { backend "azurerm" { ... } }` block.

Then, from the `bootstrap` directory, run the following command, replacing the storage account name with the value you chose:

```bash
terraform init -migrate-state \
  -backend-config="resource_group_name=rg-tfstate-platform" \
  -backend-config="storage_account_name=<YOUR_STORAGE_ACCOUNT_NAME>" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=bootstrap/platform.tfstate" \
  -backend-config="use_azuread_auth=true"
```

Terraform will ask whether you want to copy the existing local state to the new backend. Answer **yes**. This creates the first remote state blob: `bootstrap/platform.tfstate`.

Verify it:

```bash
terraform state list
terraform init
```

Keep the local backup file Terraform creates during migration in a secure location until you have verified the remote state. Do not commit state or plan files.

**Important:** do not run the first bootstrap `terraform init` with the remote backend block enabled before the storage account exists. That is why the block is commented for the first run.

## 5. Configure each environment/region backend

All environment backend files point to the same resource group, storage account and container. Only the `key` changes.

Update `storage_account_name` in all four files under `environments/` to the exact account created in Step 4. The committed example value `sttfstateREPLACEUNIQUE` is a placeholder and will not work until replaced.

Example `environments/dev/uksouth/backend.hcl`:

```hcl
resource_group_name  = "rg-tfstate-platform"
storage_account_name = "<YOUR_STORAGE_ACCOUNT_NAME>"
container_name       = "tfstate"
key                  = "dev/uksouth.tfstate"
```

Do not change the key to another environment's key. A unique key prevents two deployments from sharing the same Terraform state.

## 6. Configure Azure identity and permissions

### Local execution

For local bootstrap and testing, authenticate with Azure CLI:

```bash
az login
az account set --subscription "<WORKLOAD_SUBSCRIPTION_ID>"
```

The authenticated identity needs permission to manage the resources in the selected subscription. It also needs Blob data access to the central state container after migration.

### GitHub Actions: use OIDC, not client secrets

Create a Microsoft Entra application or user-assigned managed identity for each deployment environment (for example, one for `dev-uksouth` and a separate one for `prod-uksouth`). Configure a federated identity credential for the exact GitHub Environment subject:

```text
repo:<OWNER>/<REPOSITORY>:environment:<GITHUB_ENVIRONMENT_NAME>
```

For example:

```text
repo:Nextbrand18/terraform-azure-setup-bootstrap:environment:dev-uksouth
```

Create these GitHub Environments in **Repository → Settings → Environments**:

- `dev-uksouth`
- `preprod-uksouth`
- `prod-uksouth`
- `prod-eastus`

For each GitHub Environment, add the following as **environment variables** (not source-code values):

| Variable | Value |
|---|---|
| `AZURE_CLIENT_ID` | Client/application ID of that environment's federated identity |
| `AZURE_TENANT_ID` | Microsoft Entra tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Subscription ID for the workload deployment |

Assign the identity:

- **Storage Blob Data Contributor** on the central state storage account (or, where supported by your governance model, the specific state container). This is required to read/write/lock the state blob.
- **Contributor** on the workload subscription if this Terraform root is responsible for creating resource groups as well as their resources. If resource groups are provisioned separately, scope Contributor to only the resource groups that the identity manages.
- Do not grant routine deployment identities Owner, User Access Administrator or permission to create role assignments. Manage RBAC changes separately through an approved privileged process.

The central state account can be in a different subscription from the workloads, provided the identity is in the appropriate tenant and has the required Blob data-plane permission on that storage account.

For production GitHub Environments, configure required reviewers and restrict deployment branches. The workflow uses the GitHub Environment as its OIDC subject, so the federated credential name/subject must match exactly. Do not create a broad branch-based production credential.

## 7. Deploy using the manually triggered workflow

The deployment workflow is **manual only**. It does not run on push or pull request.

1. Push the repository changes to GitHub.
2. Open **Actions → Terraform deployment → Run workflow**.
3. Select a target: `dev-uksouth`, `preprod-uksouth`, `prod-uksouth` or `prod-eastus`.
4. Select `plan` first. This runs Terraform plan and uploads the binary plan as a short-lived artifact for inspection. Downloading the artifact is optional; do not edit it.
5. Review the plan output in the workflow log.
6. When ready, run the workflow again and select `apply`. The GitHub Environment's protection rules (for example, required production reviewers) are evaluated before the job starts. The workflow creates a fresh plan and applies that exact saved plan file in the same run.

The apply operation is not an approval bypass: configure required reviewers on the production GitHub Environments. The plan-only run and apply run are separate runs; the apply run deliberately generates a new plan so it does not apply a stale plan from an earlier run.

The workflow serialises deployments per target to reduce the chance of concurrent changes to the same state. Terraform's backend state lock provides an additional safeguard.

## 8. Run validation manually

Open **Actions → Terraform validation → Run workflow**. This checks formatting, initialises each root without a backend, validates the Terraform configuration, and runs TFLint and Checkov. It does not deploy Azure resources.

## 9. Add another environment or region later

For example, to add `prod/westus2`:

1. Create `environments/prod/westus2/`.
2. Add `backend.hcl` with the existing central storage resource group/account/container and a new key, such as `prod/westus2.tfstate`.
3. Add `terraform.tfvars` with `environment = "prod"`, `region = "westus2"`, and the resource group/network/VM definitions for that region.
4. Add a GitHub Environment such as `prod-westus2`, its OIDC federated credential and the three Azure environment variables.
5. Add `prod-westus2` to the `target` choices in `.github/workflows/deploy.yml`.
6. Configure production reviewers/branch restrictions and run a plan before applying.

No changes to the central storage account or bootstrap stack are required for a new environment/region.

## 10. State storage security and operations

The backend module configures HTTPS-only traffic, TLS 1.2 minimum, private container access, Azure AD authentication (shared key access disabled), blob versioning, soft delete and a `CanNotDelete` management lock.

The example keeps public network access enabled so standard GitHub-hosted runners can reach the backend. Do not disable it until the runner has a working private endpoint/private DNS or another approved network path. A private endpoint without runner connectivity will break Terraform init/plan/apply.

Also plan to enable storage diagnostics/alerts, review access regularly, and periodically test recovery using blob versions/soft-deleted state. Treat Terraform state as sensitive: it can contain infrastructure metadata and secrets. Never publish state files or plan artifacts publicly.

## 11. Important operating rules

- Never use the same backend key for two environment/region deployments.
- Never delete the central storage account to clean up a workload.
- Do not run `terraform destroy` against the bootstrap stack as a routine cleanup operation.
- Do not commit `.tfstate`, `.tfplan`, private SSH keys, client secrets or populated local tfvars files.
- Generate and commit the Terraform provider lock files for both roots after running `terraform init` in `bootstrap/` and `terraform/`.
- Test in Dev, then Pre-prod, before Production.
- Review every plan. A successful workflow run does not replace an architecture/security review.
