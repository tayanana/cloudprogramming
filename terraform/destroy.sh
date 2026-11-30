#!/usr/bin/env bash
# Removes the stack. Extra args are passed to terraform destroy.
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v terraform >/dev/null 2>&1; then
  echo "Terraform is not installed, so this directory cannot be destroyed from here."
  exit 1
fi

if [ ! -d .terraform ]; then
  echo "Running terraform init first"
  terraform init -input=false
fi

echo "This will delete the VPC, load balancer, NAT Gateways, instances, and the other resources in this state file."
terraform destroy -input=false -auto-approve "$@"

echo "Destroy finished."
