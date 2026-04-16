#!/usr/bin/env bash

set -euo pipefail
echo "1 - setting variables and creating local folders if needed..."

LOG_DIR="logs"
LOG_ROLE="$LOG_DIR/role.log"
LOG_LAMBDA="$LOG_DIR/lambda-create.log"
LOG_INVOKE="$LOG_DIR/lambda-invoke.json"

ROLE_NAME="lambda-role-sample"
LAMBDA_NAME="hello-cli"
ZIP_FILE="function.zip"
RUNTIME="nodejs22.x"

mkdir -p "$LOG_DIR"

echo "2 - creating role in AWS..."
if aws iam get-role --role-name "$ROLE_NAME" >/dev/null 2>&1; then
  echo "Role already exists. Reusing it..."
  aws iam get-role \
    --role-name "$ROLE_NAME" \
    | tee "$LOG_ROLE"
else
  aws iam create-role \
    --role-name "$ROLE_NAME" \
    --assume-role-policy-document file://policy.json \
    | tee "$LOG_ROLE"
fi

ROLE_ARN="$(aws iam get-role \
  --role-name "$ROLE_NAME" \
  --query 'Role.Arn' \
  --output text)"

aws iam attach-role-policy \
  --role-name "$ROLE_NAME" \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole >/dev/null

echo "Waiting for IAM role propagation..."
sleep 10

echo "3 - generating the zip package from index.js..."
rm -f "$ZIP_FILE"
powershell.exe -NoProfile -Command "Compress-Archive -Path 'index.js' -DestinationPath '$ZIP_FILE'"

echo "4 - creating or updating Lambda..."
if aws lambda get-function --function-name "$LAMBDA_NAME" >/dev/null 2>&1; then
  echo "Function already exists. Updating code..."
  aws lambda update-function-code \
    --function-name "$LAMBDA_NAME" \
    --zip-file "fileb://$ZIP_FILE" \
    | tee "$LOG_LAMBDA"
else
  aws lambda create-function \
    --function-name "$LAMBDA_NAME" \
    --zip-file "fileb://$ZIP_FILE" \
    --handler index.handler \
    --runtime "$RUNTIME" \
    --role "$ROLE_ARN" \
    | tee "$LOG_LAMBDA"
fi

echo "5 - invoking Lambda..."
aws lambda invoke \
  --function-name "$LAMBDA_NAME" \
  --log-type Tail \
  "$LOG_INVOKE"

## if it is necessary to update the Lambda again, rebuild the zip and send it to AWS
#echo "6 - update lambda"
#rm -f "$ZIP_FILE"
#powershell.exe -NoProfile -Command "Compress-Archive -Path 'index.js' -DestinationPath '$ZIP_FILE'"

#aws lambda update-function-code \
#  --function-name "$LAMBDA_NAME" \
#  --zip-file "fileb://$ZIP_FILE" \
#  --publish \
#  | tee "$LOG_LAMBDA"


echo "6 - cleaning up created resources..."
aws lambda delete-function \
  --function-name "$LAMBDA_NAME"

aws iam detach-role-policy \
  --role-name "$ROLE_NAME" \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole

aws iam delete-role \
  --role-name "$ROLE_NAME"
