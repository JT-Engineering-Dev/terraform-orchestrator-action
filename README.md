# Terraform Orchestrator Action

Reusable GitHub Action that runs Terraform in a given directory:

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

## Example

```yaml
- name: Terraform dev
  uses: JT-Engineering-Dev/terraform-orchestrator-action@v0.1.0
  with:
    working-directory: terraform
    workspace: dev
    var-file: environments/dev.tfvars
    command: plan-apply
    
### 5. Commit and push (and tag so you can consume it)

From `terraform-orchestrator-action` root:

```bash
git add action.yml entrypoint.sh README.md
git commit -m "Initial Terraform Orchestrator Action"
git push origin main

git tag v0.1.0
git push origin v0.1.0
