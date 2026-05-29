#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# deploy.sh — Deploy / update the SVC-001 EC2 CloudFormation stack
# Usage:
#   ./deploy.sh [dev|staging|prod] [stack-name]
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

ENVIRONMENT="${1:-dev}"
STACK_NAME="${2:-ecommerce-svc001-ec2-${ENVIRONMENT}}"
TEMPLATE_FILE="ec2-instance.yaml"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "▶  Validating template..."
aws cloudformation validate-template \
  --template-body "file://${TEMPLATE_FILE}" \
  --region "${REGION}"

echo "▶  Deploying stack: ${STACK_NAME} (env=${ENVIRONMENT}, region=${REGION})"
aws cloudformation deploy \
  --template-file "${TEMPLATE_FILE}" \
  --stack-name "${STACK_NAME}" \
  --region "${REGION}" \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
      Environment="${ENVIRONMENT}" \
  --tags \
      ManagedBy=ace \
      Environment="${ENVIRONMENT}" \
      Project=d1cdda61-54a8-4064-9282-f98159a67d66 \
      Service=SVC-001 \
  --no-fail-on-empty-changeset

echo "▶  Fetching stack outputs..."
aws cloudformation describe-stacks \
  --stack-name "${STACK_NAME}" \
  --region "${REGION}" \
  --query "Stacks[0].Outputs" \
  --output table

echo "✅  Done. Connect via SSM:"
INSTANCE_ID=$(aws cloudformation describe-stacks \
  --stack-name "${STACK_NAME}" \
  --region "${REGION}" \
  --query "Stacks[0].Outputs[?OutputKey=='InstanceId'].OutputValue" \
  --output text)
echo "   aws ssm start-session --target ${INSTANCE_ID} --region ${REGION}"