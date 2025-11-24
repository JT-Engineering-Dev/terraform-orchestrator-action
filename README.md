# JT Terraform Engine

JT Engineering's shared GitHub Action for running Terraform end-to-end. Drop it into any repo to eliminate boilerplate plan/apply scripts:

- Installs Terraform
- Runs `terraform init`
- Selects or creates a workspace
- Runs `plan`, `plan+apply`, or `destroy`

> This Action does **not** log in to any cloud.  
> Your workflow must authenticate (Azure / AWS / GCP) before calling it.

## Inputs

- `working-directory` – directory with Terraform config (default: `.`)
- `var-file` – tfvars file relative to working-directory (optional)
- `workspace` – Terraform workspace name (default: `default`)
- `command` – `plan`, `plan-apply`, or `destroy` (default: `plan-apply`)
- `terraform-version` – Terraform version (default: `1.7.5`)
- `extra-args` – extra flags for plan/destroy (optional)
- `backend-config-file` – path (relative to working-directory) passed to `terraform init -backend-config=...`

## Example

```yaml
- name: Terraform dev
  uses: JT-Engineering-Dev/terraform-engine@v1
  with:
    working-directory: terraform
    workspace: dev
    var-file: environments/dev.tfvars
    command: plan-apply
