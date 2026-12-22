#!/usr/bin/env bash
set -euo pipefail

STACK="stg"
CLOUD_STACK="vHugo00-org/stg"
CLOUD_URL="https://api.pulumi.com"
REGION="us-east-1"
STATE_BUCKET="vhugo00-iac-state"
STATE_URL="s3://${STATE_BUCKET}?region=${REGION}"

cd "$(dirname "$0")/.."

if [ -z "${PULUMI_CONFIG_PASSPHRASE:-}" ]; then
  echo "Set PULUMI_CONFIG_PASSPHRASE before running." >&2
  exit 1
fi

if ! aws s3api head-bucket --bucket "$STATE_BUCKET" --region "$REGION" >/dev/null 2>&1; then
  echo "Creating the state bucket..."
  aws s3api create-bucket --bucket "$STATE_BUCKET" --region "$REGION" >/dev/null
fi

aws s3api put-public-access-block --bucket "$STATE_BUCKET" --region "$REGION" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-versioning --bucket "$STATE_BUCKET" --region "$REGION" \
  --versioning-configuration Status=Enabled

STACKS="$(PULUMI_BACKEND_URL="$STATE_URL" pulumi stack ls --json)"

if grep -Eq "\"name\": \"(organization/iac/)?${STACK}\"" <<<"$STACKS"; then
  echo "Stack ${STACK} already exists in S3. Nothing was changed." >&2
  exit 1
fi

umask 077
STATE_FILE="$(mktemp)"
trap 'rm -f "$STATE_FILE"' EXIT

echo "Exporting state from Pulumi Cloud..."
PULUMI_BACKEND_URL="$CLOUD_URL" pulumi stack export \
  --stack "$CLOUD_STACK" --show-secrets --file "$STATE_FILE"

echo "Importing state into S3..."
export PULUMI_BACKEND_URL="$STATE_URL"
pulumi stack init "$STACK" --secrets-provider passphrase
pulumi stack import --stack "$STACK" --file "$STATE_FILE"

pulumi preview --stack "$STACK"
