#!/usr/bin/env bash
set -euo pipefail

echo "🔧 Terraform Orchestrator starting..."

WORKING_DIR="${INPUT_WORKING_DIR:-.}"
VAR_FILE="${INPUT_VAR_FILE:-}"
WORKSPACE="${INPUT_WORKSPACE:-default}"
COMMAND="${INPUT_COMMAND:-plan-apply}"
EXTRA_ARGS="${INPUT_EXTRA_ARGS:-}"
BACKEND_CONFIG_FILE="${INPUT_BACKEND_CONFIG_FILE:-}"

echo "  - working directory: ${WORKING_DIR}"
echo "  - workspace: ${WORKSPACE}"
echo "  - command: ${COMMAND}"
if [[ -n "${VAR_FILE}" ]]; then
  echo "  - var-file: ${VAR_FILE}"
fi
if [[ -n "${EXTRA_ARGS}" ]]; then
  echo "  - extra-args: ${EXTRA_ARGS}"
fi
if [[ -n "${BACKEND_CONFIG_FILE}" ]]; then
  echo "  - backend-config: ${BACKEND_CONFIG_FILE}"
fi

cd "${WORKING_DIR}"

INIT_ARGS=()
if [[ -n "${BACKEND_CONFIG_FILE}" ]]; then
  if [[ -f "${BACKEND_CONFIG_FILE}" ]]; then
    INIT_ARGS+=("-backend-config=${BACKEND_CONFIG_FILE}")
  else
    echo "::warning::Backend config file '${BACKEND_CONFIG_FILE}' not found. Falling back to default terraform init."
  fi
fi

echo "📦 terraform init ${INIT_ARGS[*]}"
terraform init "${INIT_ARGS[@]}"

echo "📁 selecting/creating workspace: ${WORKSPACE}"
if terraform workspace list | grep -q " ${WORKSPACE}\$"; then
  terraform workspace select "${WORKSPACE}"
else
  terraform workspace new "${WORKSPACE}"
fi

PLAN_ARGS=()
if [[ -n "${VAR_FILE}" ]]; then
  PLAN_ARGS+=("-var-file=${VAR_FILE}")
fi
if [[ -n "${EXTRA_ARGS}" ]]; then
  # shellcheck disable=SC2206
  PLAN_ARGS+=(${EXTRA_ARGS})
fi

case "${COMMAND}" in
  plan)
    echo "📝 terraform plan ${PLAN_ARGS[*]}"
    terraform plan "${PLAN_ARGS[@]}"
    ;;

  plan-apply)
    echo "📝 terraform plan -out=tfplan ${PLAN_ARGS[*]}"
    terraform plan -out=tfplan "${PLAN_ARGS[@]}"
    echo "🚀 terraform apply tfplan"
    terraform apply -auto-approve tfplan
    ;;

  destroy)
    echo "💣 terraform destroy ${PLAN_ARGS[*]}"
    terraform destroy -auto-approve "${PLAN_ARGS[@]}"
    ;;

  *)
    echo "❌ Unknown command: ${COMMAND}"
    echo "   Supported: plan, plan-apply, destroy"
    exit 1
    ;;
esac

echo "✅ Terraform Orchestrator completed successfully."
