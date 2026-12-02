# Azure Terraform platform bootstrap

This repository deploys Azure workload infrastructure with Terraform. Each environment owns **one dedicated Terraform state Storage Account and Blob container**. All regions within that environment use the same backend account/container but have separate state keys.

Deploy environments independently: create **dev** first, then create **preprod** or **prod** only when required. Creating a new environment does not recreate or modify another environment's backend.

## Architecture

| Environment | Dedicated backend resource group | Dedicated Storage Account | Example regional state keys |
|---|---|---|---|
| dev | `rg-tfstate-dev` | `bootstrap/environments/dev/terraform.tfvars` | `dev/uksouth.tfstate` |
| preprod | `rg-tfstate-preprod` | `bootstrap/environments/preprod/terraform.tfvars` | `preprod/uksouth.tfstate` |
| prod | `rg-tfstate-prod` | `bootstrap/environments/prod/terraform.tfvars` | `prod/uksouth.tfstate`, `prod/eastus.tfstate` |

- One backend Storage Account and one private container per environment.
- Backend Storage Account region is independent of workload regions.
- Each workload environment/region has a unique Blob state key.
- Bootstrap state is stored at `bootstrap/backend.tfstate` in that environment's backend.
- Backend resource details come from `bootstrap/environments/<environment>/terraform.tfvars`.
- Workload resource details come from `environments/<environment>/<region>/terraform.tfvars`.
- Subscription and OIDC identity come from GitHub Environment variables and standard `ARM_*` environment variables, not workflow inputs or tfvars.
- All Azure role assignments are managed externally. No workflow or Terraform module creates, changes or removes RBAC assignments.
- All workflows are manually triggered.

## Repository layout

- `bootstrap/`: Terraform root for provisioning an environment's backend.
- `bootstrap/environments/<environment>/terraform.tfvars`: backend resource configuration.
- `modules/azurerm-backend/`: resource group, Storage Account, container, protection and management lock.
- `terraform/`: workload Terraform root.
- `environments/<environment>/<region>/`: workload tfvars and backend config.
- `.github/workflows/`: backend creation, migration, maintenance, identity verification, deployment and validation.



> **Existing central-backend warning:** this refactor changes the former shared backend design into one backend per environment. If the previous central Storage Account has already been created or contains Terraform state, do not run the new first-run workflow against an environment that already has backend resources, and do not abandon or delete the old account. First inventory the existing state blobs and resources, then plan a controlled state migration/import for each environment. The first-run workflow is only for a genuinely new environment backend.

## 1. Prerequisites

1. An Azure subscription for each environment's backend resources (subscriptions may be the same or different).
2. One Microsoft Entra OIDC identity for each GitHub Environment: `dev`, `preprod`, `prod`.
3. GitHub Environments configured with the variables below and federated identity credentials.
4. An external approved process for assigning Azure permissions.
5. A globally unique Storage Account name per environment (3–24 lowercase letters/numbers).
6. Keep Storage Account public network access enabled initially if GitHub-hosted runners have no private network path.

Replace the example Storage Account names in the three bootstrap tfvars files with globally unique names before running the workflows. The example names are placeholders, not guaranteed to be available.

## 2. Configure GitHub Environments and OIDC

Create these exact GitHub Environments under Repository → Settings → Environments: `dev`, `preprod`, `prod`.

Configure these environment variables in each:

| Variable | Purpose |
|---|---|
| `AZURE_CLIENT_ID` | Client/application ID of the environment OIDC identity |
| `AZURE_TENANT_ID` | Microsoft Entra tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Subscription for that environment's backend and workload resources |

Workflows export these as `ARM_CLIENT_ID`, `ARM_TENANT_ID`, and `ARM_SUBSCRIPTION_ID`. The AzureRM provider reads the subscription from `ARM_SUBSCRIPTION_ID`; there is no subscription workflow input or tfvars variable.

Configure the federated credential subject:

```
repo:<OWNER>/<REPOSITORY>:environment:<GITHUB_ENVIRONMENT_NAME>
```

Example:

```
repo:Nextbrand18/terraform-azure-setup-bootstrap:environment:dev
```

Use required reviewers and deployment branch restrictions for `preprod` and `prod` as appropriate.

### Azure permissions — external process only

Before backend creation, the environment identity needs sufficient subscription-scope permissions to create the resource group, Storage Account, Blob container and management lock. Subscription-level Contributor is one possible permission model.

After backend creation, an administrator must grant that identity Storage Blob Data Contributor on that environment's Storage Account or approved container scope. This is required for Blob state read/write/lease operations.

The identity must also have the workload permissions required for deployments. Preserve the existing subscription-level permission model. This repository does not create or modify role assignments.

## 3. Create the first environment backend

Start with **dev**. The backend resource group and Storage Account must not already exist. The initial apply uses local state because the remote backend has not yet been created.

1. Review `bootstrap/environments/dev/terraform.tfvars`.
2. Set a globally unique `state_storage_account_name`; review the resource group, location, SKU, container, retention, lock, network setting and tags.
3. Open Actions → **Bootstrap - create environment state backend** → Run workflow.
4. Select `dev` and run.

The workflow reads resource configuration from the selected environment tfvars. It checks that the resource group does not already exist, then runs Terraform init, validate, plan and apply using local state. It uploads the local bootstrap state as a one-day artifact named `bootstrap-local-state-dev-<run-id>`. Record the successful run ID.

Do not rerun this first-run workflow once the backend resource group exists. Use the maintenance workflow for subsequent changes.

## 4. Grant Blob access and migrate bootstrap state

After backend creation, ask the Azure administrator to grant the `dev` identity Storage Blob Data Contributor on the new dev Storage Account (or approved container scope).

1. Open Actions → **Bootstrap - migrate environment state to Azure Blob**.
2. Select `dev` and enter the successful creation workflow's run ID.
3. Run the workflow.

It downloads the exact run's local-state artifact, reads backend settings from `bootstrap/environments/dev/terraform.tfvars`, verifies Blob access and migrates state to `bootstrap/backend.tfstate` in the dev container.

If the artifact expires, do not recreate the backend. Recover the original state securely or follow a reviewed state recovery/import process. Do not apply an empty state to existing resources.

## 5. Onboard another environment when needed

For `preprod` or `prod`, repeat this independent process:

1. Configure that GitHub Environment's OIDC variables and federated credential.
2. Review `bootstrap/environments/<environment>/terraform.tfvars`; set a unique Storage Account name and confirm all backend settings.
3. Ensure that identity has subscription-level permissions for first-run backend creation.
4. Run **Bootstrap - create environment state backend**, selecting only the required environment.
5. Have the administrator grant Blob Data Contributor on that environment's new Storage Account.
6. Run **Bootstrap - migrate environment state to Azure Blob**, using the creation run ID.
7. Run **Bootstrap - verify environment identity and state access**.

The dev backend is not reused, recreated or modified when preprod or prod is onboarded. Each environment has its own state boundary and identity.

## 6. Deploy workload regions

The deployment workflow asks for Environment (`dev`, `preprod`, `prod`), Region (for example `uksouth` or `eastus`) and Operation (`plan` or `apply`).

It selects `environments/<environment>/<region>/backend.hcl` and `terraform.tfvars`. The backend config points to that environment's Storage Account and uses a unique region-specific key. For example, `prod/uksouth` and `prod/eastus` share the prod Storage Account but use separate state keys.

Before deployment:

1. Confirm the environment backend has been created and its bootstrap state migrated.
2. Confirm the identity has Blob Data Contributor on that environment's Storage Account.
3. Review the matching workload tfvars and replace placeholders such as SSH public keys.
4. Run `plan`, review the output, then run a separate `apply` when ready. The apply run creates a fresh plan and applies that exact plan in the same run; it does not reuse an older plan artifact.
5. Use GitHub Environment protection rules for preprod and prod.

To add another workload region, create `environments/<environment>/<region>/terraform.tfvars` and `backend.hcl`. Reuse that environment's resource group, Storage Account and container, but use a new unique state key such as `prod/ukwest.tfstate`. No new backend Storage Account is needed.

## 7. Maintain an environment backend

Use Actions → **Bootstrap - maintain environment state backend** and select the environment. The workflow reads backend details from its bootstrap tfvars, configures the remote backend at `bootstrap/backend.tfstate`, then validates, plans and applies the exact saved plan.

Do not use the first-run creation workflow for routine changes. Do not destroy an environment backend as part of workload cleanup.

## 8. Security and operating rules

The backend module configures HTTPS-only traffic, TLS 1.2 minimum, private container access, shared-key authentication disabled, Entra authentication, Blob versioning, soft delete and a `CanNotDelete` management lock.

- Public network access remains enabled initially for GitHub-hosted runners. Do not disable it until runners have a working private endpoint/private DNS path or another approved route.
- Treat Terraform state and plan artifacts as sensitive. Do not commit state, plans, populated local tfvars, private SSH keys or credentials.
- Keep temporary state artifacts short-lived and repository access restricted.
- Never reuse a state key between environment/region combinations.
- Never point one environment at another environment's backend.
- Never delete a backend Storage Account to clean up workload resources.
- All Azure role assignments remain externally managed.
- Test dev first, then preprod, then prod. Review every plan before applying.

## 9. Validation

Open Actions → **Terraform validation** → Run workflow. It checks formatting, initialises both Terraform roots without a remote backend, validates configuration, and runs TFLint and Checkov. It does not authenticate to Azure or deploy resources.
