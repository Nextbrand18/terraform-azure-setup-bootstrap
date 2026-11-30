# Azure Terraform platform bootstrap

This repository provisions Azure resource groups, virtual networks, subnets and Linux VMs. It uses one central Azure Storage Account and one private Blob container for all Terraform state. Each stack/environment/region has a unique Blob key. The state account's region is independent of workload regions.

## Architecture and rules

- One central state resource group, Storage Account and private container named tfstate.
- State keys: bootstrap/platform.tfstate, dev/uksouth.tfstate, preprod/uksouth.tfstate, prod/uksouth.tfstate and prod/eastus.tfstate.
- The central resource group does not exist before the first bootstrap workflow. That workflow creates it using local Terraform state.
- One externally provisioned OIDC identity per GitHub Environment. The selected identity is reused for bootstrap and workload deployment.
- All Azure role assignments are managed outside this repository. No workflow or Terraform module creates, updates or removes RBAC assignments.
- All workflows are manually triggered; none runs on push or pull request.

## Repository layout

- bootstrap/: central state infrastructure, initially using local state.
- modules/azurerm-backend/: state resource group, account, container, protection and lock.
- modules/azurerm-vnet/ and modules/azurerm-linux-vm/: workload modules.
- terraform/: workload Terraform root.
- environments/: per-environment/region backend and tfvars files.
- .github/workflows/: four bootstrap workflows, deployment and validation.

## 1. Prerequisites

1. An Azure subscription for central state resources (may be a management subscription).
2. A Microsoft Entra application or user-assigned managed identity for each GitHub Environment, with an environment-scoped federated identity credential.
3. GitHub Environments and variables configured as described below.
4. An external approved process for assigning Azure permissions.
5. A globally unique Storage Account name (3–24 lowercase letters/numbers), state region and replication SKU. Examples use UK South and ZRS.
6. Keep public network access enabled initially because GitHub-hosted runners need a network path to the state account.

Replace placeholder SSH public keys in workload tfvars before VM deployment. Never commit private keys.

## 2. Configure GitHub Environments and OIDC

Create these exact GitHub Environments under Repository → Settings → Environments:

- dev-uksouth
- preprod-uksouth
- prod-uksouth
- prod-eastus

Add these environment variables to each environment:

| Variable | Value |
|---|---|
| AZURE_CLIENT_ID | Client/application ID of the existing OIDC identity |
| AZURE_TENANT_ID | Microsoft Entra tenant ID |
| AZURE_SUBSCRIPTION_ID | Subscription ID for workload deployment |

The bootstrap workflows accept the state subscription ID as an input because the state resource group may not exist yet and the state subscription may differ from the workload subscription.

Configure each federated credential subject exactly as:

    repo:<OWNER>/<REPOSITORY>:environment:<GITHUB_ENVIRONMENT_NAME>

Example:

    repo:Nextbrand18/terraform-azure-setup-bootstrap:environment:dev-uksouth

Use the exact GitHub Environment name. Configure required reviewers and deployment branch restrictions on production Environments.

### Azure permissions — external process only

These permissions must be assigned before the relevant workflow; this repository does not assign them:

- Before first bootstrap, the selected identity needs sufficient subscription-scope permissions in the state subscription to create the resource group, Storage Account, Blob container and management lock. Subscription-level Contributor is one suitable option.
- After storage creation, an administrator must grant that same identity Storage Blob Data Contributor on the state Storage Account (or approved container scope). This is required for Blob state read/write/lease operations.
- For workload deployment, the same selected environment identity must already have the workload permissions you intend to use. Retain your existing subscription-level permission model; this repository does not change role scope.
- If state and workload resources are in different subscriptions, the same identity needs appropriate externally assigned permissions in both.

No workflow contains RBAC assignment operations or Terraform azurerm_role_assignment resources.

## 3. First run — create the central backend

This is a one-time operation. The state resource group must not already exist. The first apply uses local state because the remote backend has not yet been created.

1. Open Actions → Bootstrap - create central Terraform state backend → Run workflow.
2. Select a GitHub Environment whose OIDC identity already has the required permissions in the state subscription.
3. Supply state_resource_group_name (for example rg-tfstate-platform), state_storage_account_name (globally unique), state_location (for example uksouth), replication_type (for example ZRS) and state_subscription_id.
4. Run and wait for success.

The workflow checks that the resource group does not already exist, logs in with the selected OIDC identity, and runs Terraform init/validate/plan/apply in bootstrap/. The Terraform module creates the resource group, Storage Account, private container, data protection settings and CanNotDelete lock.

The workflow uploads local bootstrap state as a one-day artifact named bootstrap-local-state-<run-id>. Record the successful run ID. State is sensitive; restrict repository access and do not share the artifact.

Do not rerun this first-run workflow after the resource group exists. Use the maintenance workflow for later changes.

## 4. Grant Blob access and migrate bootstrap state

The state account now exists, but the OIDC identity still needs Blob data-plane access.

1. Ask your Azure administrator to grant the same selected OIDC identity Storage Blob Data Contributor on the state account (or approved container scope). This is an external RBAC operation.
2. Open Actions → Bootstrap - migrate state to Azure Blob → Run workflow.
3. Select the same GitHub Environment identity.
4. Enter bootstrap_run_id (the successful run ID from step 3), state_resource_group_name, state_storage_account_name and state_subscription_id.
5. Run the workflow.

The workflow downloads the artifact from that exact run, verifies container access using Entra authentication, creates a temporary backend configuration and runs terraform init -migrate-state. It migrates state to tfstate/bootstrap/platform.tfstate, lists the remote state resources and verifies the Blob exists. The temporary backend file is created only on the runner and is not committed.

If the artifact has expired, do not recreate the backend. Recover the original state securely or follow a reviewed state recovery/import process before continuing. Do not apply an empty state to existing resources.

## 5. Verify each environment identity

After Blob access has been assigned, run Actions → Bootstrap - verify environment identity and state access once for each GitHub Environment. Supply the state resource group, account and subscription. The workflow verifies OIDC login and Blob read/write/delete by creating and removing a small temporary access-check Blob. It does not create or change role assignments.

If it fails, have the administrator review the external role assignment, tenant, subscription, federated subject and storage network access.

## 6. Deploy workload environments

Each environment/region has a separate backend key under environments/<environment>/<region>/backend.hcl.

1. Confirm the selected GitHub Environment has AZURE_CLIENT_ID, AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID.
2. Confirm its identity already has workload permissions and Blob Data Contributor access to central state.
3. Review the matching terraform.tfvars and replace placeholders such as SSH public keys.
4. Open Actions → Terraform deployment → Run workflow.
5. Select dev-uksouth, preprod-uksouth, prod-uksouth or prod-eastus and choose plan.
6. Review the plan output and optional short-lived plan artifact.
7. When ready, run again with apply. The apply run generates a fresh plan and applies that exact saved plan in the same run. GitHub Environment protection rules apply before the job runs.

The plan and apply runs are separate. The apply run intentionally generates a fresh plan instead of applying an old plan artifact that may be stale. Configure required reviewers for production. Workflow concurrency and Terraform state locking protect against overlapping operations on the same state.

## 7. Maintain central state infrastructure

After migration, use Actions → Bootstrap - maintain central state infrastructure → Run workflow for reviewed changes to the bootstrap stack. Select an environment whose identity has Blob access and provide the state resource group, account and subscription. The workflow dynamically configures the remote backend at bootstrap/platform.tfstate, validates, plans and applies the exact saved plan. Do not use the first-run creation workflow for routine maintenance or destroy the bootstrap stack as routine cleanup.

## 8. Manual validation

Open Actions → Terraform validation → Run workflow. It checks formatting, initialises both roots without a remote backend, validates the configuration, and runs TFLint and Checkov. It does not authenticate to Azure or deploy resources.

## 9. Add another environment or region

For example, to add prod/westus2:

1. Create environments/prod/westus2/.
2. Add backend.hcl using the existing state resource group, account and tfstate container, with unique key prod/westus2.tfstate.
3. Add terraform.tfvars with environment = prod, region = westus2 and intended resource/network/VM definitions.
4. Create a GitHub Environment such as prod-westus2 and its federated credential with subject repo:<OWNER>/<REPOSITORY>:environment:prod-westus2.
5. Add AZURE_CLIENT_ID, AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID variables.
6. Have the administrator assign required workload and state Blob permissions externally.
7. Add prod-westus2 to the target choices in deploy.yml and to bootstrap workflow target choices if using that environment for bootstrap operations.
8. Configure production reviewers, run identity onboarding, then plan and review before apply.

No new state account is required. Never reuse a backend key.

## 10. State security

The backend configures HTTPS-only traffic, TLS 1.2 minimum, private container access, shared-key authentication disabled, Entra authentication, Blob versioning, soft delete and a CanNotDelete management lock.

Public network access is intentionally enabled initially for GitHub-hosted runner access. Do not disable it until runners have working private endpoint/private DNS connectivity or another approved route. A private endpoint alone does not give a hosted runner connectivity.

Treat Terraform state and plan files as sensitive. Do not commit state, plans, populated local tfvars, private SSH keys or credentials. Keep artifact retention short and access restricted. Enable storage diagnostics/alerts and periodically test recovery using Blob versions and soft-deleted state.

## 11. Operating rules

- Azure role assignments are always managed outside this repository.
- The first bootstrap workflow creates the previously nonexistent state resource group and uses local state; the separate migration workflow moves it to Blob.
- Do not rerun the first-run workflow after the state resource group exists.
- Never share a state key between environments or regions.
- Never delete the central state account to clean up workload resources.
- Review every plan and test Dev before Pre-prod and Production.
- Generate and commit provider lock files after running Terraform init in both roots in a trusted development environment.
