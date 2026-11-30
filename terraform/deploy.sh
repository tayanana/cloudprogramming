#!/usr/bin/env bash
# Builds the stack. Extra args are passed to terraform apply.
# Example for a cheaper test: ./deploy.sh -var single_nat_gateway=true
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v terraform >/dev/null 2>&1; then
  echo "Terraform is not installed."
  echo "Install Terraform 1.5 or newer, then run this script again."
  echo "https://developer.hashicorp.com/terraform/install"
  exit 1
fi

echo "Using Terraform:"
terraform version

if ! aws sts get-caller-identity >/dev/null 2>&1; then
  if ! command -v aws >/dev/null 2>&1; then
    echo "The AWS CLI is not installed. Terraform can still run if AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY are set."
  else
    echo "AWS credentials were not found. Run 'aws configure' or export your keys, then try again."
    exit 1
  fi
fi

echo "Running terraform init"
terraform init -input=false

echo "Running terraform validate"
terraform validate

echo "Running terraform apply"
terraform apply -input=false -auto-approve "$@"

echo
echo "Apply finished. Useful outputs:"
terraform output
echo
echo "Open the cloudfront_domain_name value in a browser."
echo "When you are done, run ./destroy.sh so the NAT Gateways and the load balancer stop billing."
