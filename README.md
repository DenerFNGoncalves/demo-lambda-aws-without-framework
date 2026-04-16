# AWS Lambda Demo Without Framework

This repository is an introductory class exercise using **AWS Lambda + Node.js** without frameworks such as Serverless Framework or AWS SAM.

The purpose of the class is to understand the basics more directly through **AWS CLI**, **IAM**, manual `.zip` packaging, Lambda creation, invocation, and cleanup.

## Class Goal

This project was built as a self-contained sample for a single class module.

The idea is to:

- create the required AWS resources manually
- invoke the Lambda to confirm it works
- save the command outputs locally for study
- remove the created resources at the end

This class does not aim to leave reusable infrastructure behind or create dependencies for later classes.

## What Happens In This Exercise

- an IAM role for Lambda is created or reused
- the AWS managed policy `AWSLambdaBasicExecutionRole` is attached
- `index.js` is packaged into `function.zip`
- the Lambda function is created or updated in AWS
- the function is invoked
- local output files are written under `logs/`
- the Lambda function and IAM role are deleted at the end

## Project Structure

- `index.js`: Lambda function source code
- `run.sh`: script used to create, invoke, and clean up the sample
- `policy.json`: IAM trust policy used by the role
- `logs/`: saved command outputs generated during execution

## Requirements

- an AWS account with local credentials configured
- AWS CLI installed and authenticated
- PowerShell available in the environment
- Bash available to run `run.sh`

This version of the exercise was adapted for a Windows local environment. Bash is used to run the script, and PowerShell is used to create the deployment `.zip` file.

## How To Run

```bash
bash run.sh
```

Execution flow:

1. create or reuse the `lambda-role-sample` IAM role using `policy.json`
2. attach the basic Lambda execution policy
3. generate `function.zip` from `index.js`
4. create or update the `hello-cli` Lambda function
5. invoke the function
6. save the command outputs under `logs/`
7. delete the Lambda function and IAM role

The cleanup step is intentional. This sample was designed to finish without leaving AWS resources created by the class still deployed.

## Example Response Payload

```json
{
  "hello": "world"
}
```

The invocation output saved in `logs/lambda-invoke.json` is the Lambda response payload for this exercise.

## Lambda Function

The `index.js` file exports the following handler:

```js
async function handler(event, context) {
  console.log('Environment: ', JSON.stringify(process.env, null, 2));
  console.log('Event: ', JSON.stringify(event, null, 2));

  return {
    hello: "world"
  };
}
```

## Notes

- this is an educational sample
- the script demonstrates the full cycle of create, test, and cleanup
- the current `run.sh` is the updated Windows-adapted version of the class exercise
- the goal is to study the flow itself, not to keep the Lambda deployed after execution
