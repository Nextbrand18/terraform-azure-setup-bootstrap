# Enterprise Multi-Region & Multi-Subscription Terraform Architecture (Azure)

This repository implements an enterprise-grade, multi-region, and multi-subscription Terraform architecture on **Microsoft Azure**. It enforces strict blast-radius isolation, keyless OpenID Connect (OIDC) authentication via Entra ID, native Blob Lease state locking, and DRY modular infrastructure code.

---

## 1. Repository Structure

```text
├── .github/
│   └── workflows/
│       ├── bootstrap.yml               # Manual workflow to manage remote state backends & OIDC
│       └── workload.yml                # Manual workflow with Region & Environment dropdowns
│
├── bootstrap/                          # Day-1 & on-demand Backend Factory (Multi-Subscription)
│   ├── providers.tf                    # Management provider + aliased providers (dev, prod)
│   ├── backend.tf                      # Self-hosted remote backend configuration (Phase 2)
│   ├── main.tf                         # Provisions isolated regional Storage Accounts
│   ├── iam.tf                          # Entra ID App Registrations, OIDC Federation & RBAC
│   ├── variables.tf                    # Bootstrap input schema
│   ├── outputs.tf                      # Outputs Storage Account names & Entra Client IDs
│   └── terraform.tfvars                # Central registry of active Region/Environment backends
│
├── modules/                            # Reusable, versionable child modules
│   ├── azurerm-backend/                # Hardened Storage Account (Entra auth, versioning, locks)
│   ├── azurerm-vnet/                   # Virtual Network, subnets, delegations & optional NAT GW
│   └── azurerm-linux-vm/               # Linux VM, NIC, dynamic NSG & Managed Identity
│
├── terraform/                          # Unified DRY Root Workload Module
│   ├── providers.tf                    # Dynamic AzureRM provider with subscription guardrail
│   ├── backend.tf                      # Empty partial block (`backend "azurerm" {}`)
│   ├── variables.tf                    # Unified `map(object(...))` inputs for all resources
│   ├── resource_groups.tf              # Provisions workload Resource Groups
│   ├── vnet.tf                         # Calls `modules/azurerm-vnet`
│   ├── compute.tf                      # Calls `modules/azurerm-linux-vm`
│   └── outputs.tf                      # Root module outputs
│
└── environments/                       # Pure environment/region configuration pointers
    ├── uksouth/
    │   ├── dev/
    │   │   ├── backend.hcl             # Points to uksouth-dev Storage Account
    │   │   └── terraform.tfvars        # Dev subscription ID, sizing & network CIDRs
    │   └── prod/
    │       ├── backend.hcl             # Points to uksouth-prod Storage Account
    │       └── terraform.tfvars        # Prod subscription ID, HA NAT GW & sizing
    └── eastus/
        └── prod/
            ├── backend.hcl             # Points to eastus-prod Storage Account
            └── terraform.tfvars        # US Prod configuration
```

---

## 2. Architectural Highlights

* **Zero Shared Access Keys (`use_azuread_auth = true`):** Storage Account shared keys are completely disabled (`shared_access_key_enabled = false`). Both Terraform CLI and GitHub Actions authenticate to `.tfstate` blobs using **Entra ID OAuth / OIDC tokens** and `Storage Blob Data Contributor` RBAC.
* **Native State Locking:** Azure Blob Storage automatically acquires a **Blob Lease** during `terraform plan` and `terraform apply`, preventing concurrent state corruption without external databases.
* **Blast-Radius Isolation:** Each `(Region, Environment)` pair writes to its own dedicated Storage Account inside its respective Azure Subscription, protected by **Blob Versioning**, **Soft Delete**, and a **`CanNotDelete` Resource Lock**.
* **Resource-Separated Root Module:** `terraform/` splits resources cleanly across `resource_groups.tf`, `vnet.tf`, and `compute.tf` while sharing a single `variables.tf` driven by `map(object(...))` inputs.

---

## 3. Day 1: Initial Bootstrapping Steps

Because Terraform cannot store its state in an Azure Storage Account before that account exists, follow this two-phase bootstrap sequence once:

### Prerequisites
1. Ensure you are logged in locally with an Entra ID identity holding `Owner` (or `Contributor` + `User Access Administrator`) across your Management, Dev, and Prod subscriptions, plus permissions to create Entra ID App Registrations (`Application Administrator`):
   ```bash
   az login
   ```
2. Update `bootstrap/terraform.tfvars` with your real `org_prefix`, `github_org`, `github_repo`, and Azure `subscription_ids`.

### Phase 1: Provision Storage Accounts & OIDC Identities Locally
1. Navigate to the `bootstrap/` directory (ensure `bootstrap/backend.tf` remains commented out):
   ```bash
   cd bootstrap
   terraform init
   terraform plan -var-file="terraform.tfvars"
   terraform apply -var-file="terraform.tfvars"
   ```
2. Record the outputs (`tenant_id`, `management_backend`, `workload_backends`, and `github_oidc_client_ids`):
   ```bash
   terraform output
   ```

### Phase 2: Migrate Bootstrap State to Azure (Self-Hosting)
1. Open `bootstrap/backend.tf`, uncomment the `terraform { backend "azurerm" { ... } }` block, and verify `resource_group_name` and `storage_account_name` match the `management_backend` output.
2. Run state migration to upload your local `terraform.tfstate` into the Management Storage Account:
   ```bash
   terraform init -migrate-state
   ```
   Type `yes` when prompted. Verify your local `terraform.tfstate` file is now empty/removed and the state blob exists in Azure.

### Phase 3: Configure GitHub Environments & Variables
1. In your GitHub repository, navigate to **Settings -> Environments** and create three environments:
   * `bootstrap` (add required reviewers for approval gates)
   * `dev`
   * `prod` (add required reviewers for production approval gates)
2. Inside each GitHub Environment, add the following **Environment Variables**:
   * `AZURE_TENANT_ID`: Your Entra ID Tenant ID
   * `AZURE_CLIENT_ID`: The matching Client ID from `terraform output github_oidc_client_ids`
   * `AZURE_SUBSCRIPTION_ID`: The target Subscription ID (`management` for `bootstrap`, `dev` for `dev`, `prod` for `prod`)
3. Update the `storage_account_name` and `subscription_id` values in `environments/*/*/backend.hcl` and `environments/*/*/terraform.tfvars` to match your bootstrap outputs.

---

## 4. Ongoing Operational Steps

### A. Deploying or Updating Workloads via GitHub Actions
1. Go to **Actions -> Terraform Workload Deploy (Azure) -> Run workflow**.
2. Select:
   * **Target Azure Region** (`uksouth` or `eastus`)
   * **Target Environment** (`dev` or `prod`)
   * **Terraform command** (`plan`, `apply`, or `destroy`)
3. Click **Run workflow**. GitHub Actions authenticates via OIDC, loads the selected `backend.hcl` and `terraform.tfvars`, and executes against that isolated state file.

### B. Onboarding a New Region or Environment Later (e.g., `westeurope` / `prod`)
1. **Register the new backend:** Add `"westeurope-prod"` (with `region_short = "weu"`) to the `backends` map in `bootstrap/terraform.tfvars`.
2. **Provision the backend:** Run the **Terraform Bootstrap (Azure)** GitHub Action with `terraform_action = apply`. Terraform creates the new Storage Account (`st<org>tfweuprod01`), Blob Container, Resource Lock, and RBAC assignments automatically.
3. **Create environment config files:** Create `environments/westeurope/prod/backend.hcl` and `environments/westeurope/prod/terraform.tfvars`.
4. **Update workflow options:** Add `westeurope` to the `region` dropdown list in `.github/workflows/workload.yml`.

### C. Onboarding a Brand-New Azure Subscription (e.g., `staging`)
1. Add the new Subscription ID to `subscription_ids` in `bootstrap/terraform.tfvars`.
2. Add a `provider "azurerm" { alias = "staging" ... }` block in `bootstrap/providers.tf`, a corresponding `module "staging_backends"` block in `bootstrap/main.tf`, and a `staging` subscription `azurerm_role_assignment` in `bootstrap/iam.tf`.
3. Run the **Terraform Bootstrap (Azure)** workflow, create the `staging` GitHub Environment with its new `AZURE_CLIENT_ID`, and add `staging` to `.github/workflows/workload.yml`.
