# Azure Terraform platform bootstrap

This repository provisions Azure workload infrastructure and its Terraform remote-state foundations. **Each environment has its own resource group and dedicated Storage Account**. Dev, preprod and prod never share a state Storage Account.

The bootstrap Terraform root is deliberately flat. It has one tfvars file per environment; it does not contain nested environment or region directories.

## Architecture

| Environment | Backend resource group | Dedicated Storage Account | Example workload state key |
|---|---|---|---|
| dev | `rg-tfstate-<subscription>-dev` | `sttfstate<domain>dev<hash>` | `dev/uksouth.tfstate` |
| preprod | `rg-tfstate-<subscription>-preprod` | `sttfstate<domain>preprod<hash>` | `preprod/uksouth.tfstate` |
| prod | `rg-tfstate-<subscription>-prod` | `sttfstate<domain>prod<hash>` | `prod/uksouth.tfstate` |

The Storage Account belongs to an environment, not to a workload region. If Dev is initially deployed in UK South and UK West is needed later, reuse the Dev account and add a distinct state key for UK West. Creating Preprod or Prod later creates a separate account for that environment.

Within each environment account, use private Blob containers to separate platform/workload layers (for example `bootstrap`, `platform`, `connectivity`, `identity`, and `app-payments`). A state address consists of the Storage Account, container and Blob key. Never reuse a key for another state.

The current workload Terraform root is a combined platform deployment and uses the `platform` container. The other containers are provisioned as foundations for future independent Terraform roots/layers; do not assume separate containers alone split one Terraform root into independent states.

## Repository layout

```text
bootstrap/
  main.tf
  providers.tf
  variables.tf
  outputs.tf
  backend.tf
  dev.tfvars
  preprod.tfvars
  prod.tfvars
  terraform.tfvars.example

modules/
  azurerm-backend/

terraform/
  # Workload Terraform root

environments/
  dev/<region>/
  preprod/<region>/
  prod/<region>/

.github/workflows/
  bootstrap-state-backend.yml
  bootstrap-state-migrate.yml
  bootstrap-state-maintenance.yml
  bootstrap-identity-onboarding.yml
  deploy.yml
  validate.yml
```

## Backend security baseline

- Separate resource group and Storage Account for each environment.
- A `CanNotDelete` management lock scoped to the backend resource group, protecting the Storage Account and its child resources.
- HTTPS-only, TLS 1.2 minimum, private Blob containers, public nested items disabled.
- Shared-key access is disabled in the final configuration and Entra ID data-plane authentication is enabled.
- For first-time creation only, Shared Key is temporarily enabled so Terraform can create private Blob containers before Blob data-plane RBAC is assigned. After granting Storage Blob Data Contributor and migrating bootstrap state, set `shared_access_key_enabled = false` in the environment tfvars and apply through the maintenance workflow.
- Blob versioning enabled.
- Blob and container soft delete enabled with 30-day retention.
- Production replication should be ZRS or GRS (the supplied Prod tfvars uses ZRS as a starting point; select GRS if the required recovery design calls for geo-redundancy).
- Public network access is configurable. Keep it enabled for GitHub-hosted runners until a supported private network path exists.
- Optional Blob Private Endpoint, with subnet and Private DNS zone IDs supplied through the environment's tfvars.

Disabling public network access without a working private endpoint, private DNS resolution and runner VNet connectivity will break Terraform state access. A GitHub-hosted runner cannot reach a private endpoint in your VNet by default.

## 1. Bootstrap configuration

The only environment-specific bootstrap configuration files are:

- `bootstrap/dev.tfvars`
- `bootstrap/preprod.tfvars`
- `bootstrap/prod.tfvars`

Each file contains all backend resource details: resource group, Storage Account name, Azure location, containers, replication, retention, lock, network/private-endpoint options and tags.

Replace the example Storage Account names with globally unique names (3–24 lowercase letters/numbers). The example values are syntactically valid placeholders, not guaranteed to be available. Replace `subid` in resource group names with your chosen subscription identifier/abbreviation. Subscription IDs themselves are not Terraform variables or workflow inputs.

Do not put subscription IDs, client secrets or credentials in tfvars. The AzureRM provider obtains the subscription and OIDC identity from the GitHub Environment's `ARM_SUBSCRIPTION_ID`, `ARM_CLIENT_ID`, `ARM_TENANT_ID` and `ARM_USE_OIDC` environment variables.

## 2. GitHub Environments and OIDC

Create GitHub Environments named exactly `dev`, `preprod`, and `prod`.

Set these variables in each environment:

| Variable | Purpose |
|---|---|
| `AZURE_CLIENT_ID` | Client/application ID of that environment's OIDC identity |
| `AZURE_TENANT_ID` | Microsoft Entra tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Subscription for that environment |

Configure a federated credential with subject:

```
repo:<OWNER>/<REPOSITORY>:environment:<GITHUB_ENVIRONMENT_NAME>
```

Example:

```
repo:Nextbrand18/terraform-azure-setup-bootstrap:environment:dev
```

Use GitHub Environment protection/review rules for Preprod and Prod as required.

### Azure permissions (managed externally)

For first creation, the identity needs **Contributor** at subscription scope to create the resource group and backend resources, plus **Locks Contributor** (or an equivalent custom role including `Microsoft.Authorization/locks/write`) because Contributor cannot create the management lock. If Private Endpoint creation is enabled, it also needs the required network permissions on the target VNet/subnet. These permissions are assigned externally. After the Storage Account exists, an administrator must grant the identity **Storage Blob Data Contributor** at the Storage Account scope. This enables Blob container access and Terraform state read/write/lease operations using Entra ID.

**All RBAC role assignments remain externally managed.** This repository does not create, change or remove role assignments. Preserve the existing subscription-level permission model where that is the agreed approach.

## 3. Backend workflow inputs

The backend creation workflow follows the reviewed three-input structure:

| Input | GitHub Actions type | Purpose |
|---|---|---|
| `region` | Choice | Backend Storage Account's configured Azure location (for example `uksouth`) |
| `env` | Environment | Selects GitHub Environment, OIDC identity and subscription context |
| `cmd` | Choice | `plan` or `apply` |

The workflow selects `bootstrap/<env>.tfvars`. It verifies that the selected region matches `location` in that tfvars file. The region input does **not** create a region-specific backend account. Workload regions are separate and are represented in workload state keys.

The backend creation workflow uses local state for the first apply because the remote account does not exist yet. It plans and applies the exact saved plan in the same run. On apply, it uploads the local bootstrap state as a one-day artifact for the separate migration workflow. A plan-only run does not create infrastructure or upload a state artifact.

## 4. First deployment: Dev / UK South

Before running:

1. Review `bootstrap/dev.tfvars`.
2. Replace the Storage Account placeholder with a globally unique name.
3. Replace `subid` in the resource group name with the chosen subscription abbreviation.
4. Confirm `location = "uksouth"`, `shared_access_key_enabled = true` for initial creation, replication, retention, containers, lock and network settings.
5. Replace the placeholder resource-group and Storage Account names with your actual values. Update `environments/dev/uksouth/backend.hcl` to use the same names.
6. Ensure the Dev GitHub Environment OIDC identity has the required externally assigned Azure permissions.

Then:

1. Open Actions → **Bootstrap - create environment state backend**.
2. Select region `uksouth`.
3. Select GitHub Environment `dev`.
4. Select `plan` first and review the plan.
5. Run again with `apply` when ready. Record the successful workflow run ID.

The workflow creates the Dev resource group, Storage Account, private containers, protection settings and lock using local Terraform state. Do not rerun this first-creation workflow once the resource group exists.

## 5. Grant Blob access, migrate bootstrap state and disable Shared Key

After the backend creation workflow succeeds:

1. Have the Azure administrator grant the Dev identity **Storage Blob Data Contributor** at the Dev Storage Account scope.
2. Open Actions → **Bootstrap - migrate environment state to Azure Blob**.
3. Select GitHub Environment `dev`.
4. Enter the successful backend creation run ID and run the workflow. It downloads that run's local-state artifact and migrates it to the Dev account's `bootstrap` container with key `bootstrap/backend.tfstate`.
5. After migration succeeds, change `shared_access_key_enabled = true` to `shared_access_key_enabled = false` in `bootstrap/dev.tfvars` and commit that change.
6. Run **Bootstrap - maintain environment state backend** with `dev` and `plan`; review that Shared Key will be disabled, then run `apply`.

The maintenance provider uses Azure AD for Storage data-plane operations when `shared_access_key_enabled = false`. Do not disable Shared Key before Blob RBAC is effective and state migration has succeeded.

If the artifact expires, do not recreate the backend or apply an empty state. Recover the original state securely or use a reviewed state recovery/import procedure.

## 6. Future environments and workload regions

### Add Preprod or Prod

When required, independently review `bootstrap/preprod.tfvars` or `bootstrap/prod.tfvars`, configure that GitHub Environment's OIDC identity and permissions, and repeat the create → external Blob RBAC grant → migrate sequence. This does not modify Dev.

### Add another workload region

A future Dev UK West deployment reuses the Dev Storage Account and containers. Add the corresponding workload configuration under `environments/dev/ukwest/` and set its backend config to the Dev account, the relevant workload container, and a unique key such as `dev/ukwest.tfstate`.

Do not create another Dev Storage Account just because a new workload region is added. Preprod and Prod each use their own separate accounts.

## 7. Backend maintenance workflow

Use **Bootstrap - maintain environment state backend** after initial migration. It accepts GitHub Environment and `plan`/`apply`, initializes the existing remote bootstrap state (`bootstrap` container, `bootstrap/backend.tfstate` key), and plans/applies changes from the matching flat tfvars file. It does not use the first-run local-state path.

Do not use the creation workflow for routine changes and do not destroy a backend as part of workload cleanup.

## 8. Workload deployment workflow

The workload deployment workflow uses the same reviewed selection convention:

- `region`: workload region choice
- `env`: GitHub Environment
- `cmd`: `plan` or `apply`

It selects `environments/<env>/<region>/backend.hcl` and `terraform.tfvars`. Each environment's backend HCL points to that environment's dedicated account, the `platform` container, and a unique region-specific key. For example, `prod/uksouth.tfstate` and `prod/ukwest.tfstate` are separate states in the Prod account.

The workflow creates a fresh plan in each run and applies that exact plan only when `cmd=apply`. It does not apply a stale plan artifact from a previous run.

## 9. Validation and operational safeguards

Run **Terraform validation** to check formatting and validate the bootstrap and workload roots without contacting the remote backend.

- Keep public network access enabled until the CI/CD runner has a tested private route.
- Treat Terraform state and plan files as sensitive.
- Do not commit populated local state, plan files, credentials or private keys.
- Never point one environment at another environment's account.
- Never reuse a state key for different workload states.
- Do not remove the backend resource group lock without an approved recovery/maintenance process.
- Test Dev first, then Preprod, then Prod; review plans before applying.

> **Existing-backend warning:** this refactor changes the previous shared backend model. If a former central Storage Account or any environment backend already exists or contains state, do not run the first-creation workflow against it. Inventory existing resources and state blobs, then plan a controlled state migration/import. Keep the old account until all states are verified in their new locations.
