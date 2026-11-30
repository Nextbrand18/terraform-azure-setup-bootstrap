# Terraform Azure Setup Bootstrap

Modular Terraform baseline for Azure workload resource groups, virtual networks and Linux VMs across multiple region/environment combinations.

## Security model
- GitHub Actions authenticates with Azure through OIDC; no client secret.
- Use one federated credential per GitHub Environment with subject `repo:<OWNER>/<REPO>:environment:<ENVIRONMENT_NAME>`.
- Do not retain a branch-wide `ref:refs/heads/main` credential for production: it weakens the GitHub Environment approval boundary.
- Configure required reviewers and deployment branch restrictions on `uksouth-prod` and `eastus-prod`.
- Workload identities are separate per environment and receive only resource-group-scoped permissions. Keep role-assignment administration separate.
- Bootstrap is a privileged, separately operated process. Routine workload deployment identities must not manage state storage or RBAC.

## Layout
- `bootstrap/`: state storage and workload resource groups.
- `modules/`: backend, VNet and Linux VM modules.
- `terraform/`: workload composition.
- `environments/<region>/<environment>/`: backend and inputs.
- `.github/workflows/`: validation and manual deployment.

## Bootstrap
The bootstrap stack intentionally starts with local state because it creates the remote backend. Copy `bootstrap/terraform.tfvars.example` to `bootstrap/terraform.tfvars`, set real values, then run from a trusted administrator context:

```bash
cd bootstrap
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Migrate bootstrap state to a separately managed backend after creation if desired. Never make the backend depend on itself.

## GitHub configuration
Create GitHub Environments named exactly `uksouth-dev`, `uksouth-prod`, and `eastus-prod`. Add environment variables `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID`. Each client application must have only its matching environment federated credential.

Grant each workload identity the minimum role at its pre-created environment resource-group scope. Contributor is a pragmatic starting point, but a reviewed custom role is preferable. Do not grant routine deployment identities subscription-wide Contributor or role-assignment permissions.

## State hardening
The state account uses OAuth/Azure AD auth, shared-key access disabled, TLS 1.2+, blob versioning, soft delete and a management lock. Restrict storage network access using a private endpoint/private DNS or firewall allow-list after ensuring the runner has a supported network path. Add diagnostics, alerts and tested state recovery.

## Deploy
Run Actions → Terraform deployment. Select environment and operation. The job uses that GitHub Environment; production reviewers must be configured in GitHub. The workflow plans and, only when selected, applies the exact saved plan in the same job.

## Production readiness
- Generate and commit provider lock files for both roots using `terraform providers lock -platform=linux_amd64`.
- Pin all third-party actions to reviewed full commit SHAs.
- Add Azure Policy, management-group governance, diagnostics, Defender for Cloud, AMA/DCR/Log Analytics, backup, private endpoints, DNS, route tables and firewall integration to match the organisation's landing-zone design.
- Validate in a non-production subscription before production apply.

This repository is a workload bootstrap baseline, not a complete Azure Landing Zone. Connectivity, management groups, subscription vending, central monitoring, DNS, firewall and disaster recovery remain platform-level design concerns.
