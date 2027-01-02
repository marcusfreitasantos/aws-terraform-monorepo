# Pawly production Terraform

This is the Pawly root module in the AWS Terraform monorepo. Run every Terraform command from this `PAWLY/` directory.

Production only. There is no AWS development environment. Local development stays on the NestJS API with DynamoDB Local.

This module does not apply itself and does not store secret values. It creates the AWS identity that a GitHub Actions deploy can assume. The workflow itself lives in `pawly-api`.

Production region is `sa-east-1`. Changing `aws_region` does not move or delete resources already created in another region.

## Architecture

- Amazon API Gateway HTTP API
- One AWS Lambda function for the NestJS API
- Amazon DynamoDB tables used by the API
- IAM role for Lambda logs, DynamoDB access, and health checks
- Private S3 bucket for Lambda deployment artifacts
- Public-read S3 bucket for published game zips
- GitHub OIDC provider and a dedicated Lambda deploy role
- GitHub OIDC role for publishing game packages

The API authenticates requests with Firebase ID tokens inside NestJS. API Gateway does not add a second authorizer. `GET /v1/health` stays public in the application.

## Backend contract this module follows

| Item | Value in the current API |
| --- | --- |
| Runtime | Node.js ESM (`"type": "module"`), TypeScript compiled to `dist/` |
| Process entry | `src/main.ts` → `node dist/main`, listens on `PORT` |
| Lambda handler in app code | None. The process is an HTTP server, not `exports.handler` |
| Global prefix | `/v1` |
| Persistence | DynamoDB via AWS SDK, table names `<DYNAMODB_TABLE_PREFIX>-<suffix>` |

HTTP routes:

- `GET /v1/health`
- `POST /v1/users`
- `GET /v1/users/me`
- `PATCH /v1/users/me`
- `DELETE /v1/users/me`
- `POST /v1/interventions`
- `POST /v1/activity`
- `GET /v1/activity`
- `GET /v1/games`
- `PUT /v1/devices/fcm`
- `DELETE /v1/devices/fcm`

API Gateway uses a single `$default` route and forwards every path to Lambda. NestJS keeps doing the routing.

## Lambda packaging assumption

The current API has no Lambda handler. This module runs the existing HTTP server with the AWS Lambda Web Adapter:

- Runtime: `nodejs24.x` (`@types/node` is `^24`, Lambda supports Node.js 24)
- AWS provider: `~> 6.0` (needed for the `nodejs24.x` runtime identifier)
- Handler: `run.sh`
- Layer: Lambda Web Adapter `LambdaAdapterLayerX86:30`
- `run.sh` must start the real entrypoint: `node dist/main.js`

`lambda-placeholder.zip` only lets Terraform create the function. After apply, upload a production zip and leave `lifecycle.ignore_changes` in place so Terraform does not overwrite the deployed code.

The zip must contain at least:

- `run.sh` (executable, LF line endings) with `exec node dist/main.js`
- `dist/`
- production `node_modules/`
- `package.json` with `"type": "module"`
- the Firebase Admin JSON at the path in `GOOGLE_APPLICATION_CREDENTIALS`

## Environment variables

Set on the Lambda from the API schema, plus the adapter variables required to boot the HTTP server:

| Variable | Source |
| --- | --- |
| `PORT` | API schema, default `3000` |
| `DYNAMODB_TABLE_PREFIX` | API schema, default `pawly` |
| `GOOGLE_APPLICATION_CREDENTIALS` | API schema, required path to the Firebase Admin JSON |
| `S3_BUCKET_LAMBDA_ARTIFACTS` | Artifacts bucket checked by `GET /v1/health` (`pawly-prd-lambda-artifacts`) |
| `AWS_LWA_PORT` | Lambda Web Adapter, same value as `PORT` |
| `AWS_LAMBDA_EXEC_WRAPPER` | Lambda Web Adapter (`/opt/bootstrap`) |

Provided by the Lambda runtime, not set here:

- `AWS_REGION`

Not set in production:

- `DYNAMODB_ENDPOINT` — local DynamoDB only
- `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` — local DynamoDB only; Lambda uses the execution role

Do not put the Firebase JSON, AWS keys, or `prd.tfvars` in git.

## DynamoDB tables

Billing mode is `PAY_PER_REQUEST`, matching `database/tables.ts`. Default prefix `pawly`:

| Table | Hash key | Range key |
| --- | --- | --- |
| `pawly-users` | `firebaseUid` (S) | — |
| `pawly-activity` | `firebaseUid` (S) | `sk` (S) |
| `pawly-games` | `id` (S) | — |
| `pawly-devices` | `firebaseUid` (S) | `tokenHash` (S) |

The Lambda role can `GetItem`, `PutItem`, `UpdateItem`, `DeleteItem`, `Query`, `Scan`, and `DescribeTable` on these tables. `GET /v1/games` scans `pawly-games`. `GET /v1/health` calls `DescribeTable` on each table.

The same role can `s3:ListBucket` on `pawly-prd-lambda-artifacts`. `GET /v1/health` uses that permission for `HeadBucket`. The deploy role is unchanged.

## Lambda artifacts bucket

`pawly-prd-lambda-artifacts` stores Lambda zip files. The bucket is private, with public access blocked, BucketOwnerEnforced, AES256 encryption, and versioning.

Outputs: `lambda_artifacts_bucket_name`, `lambda_artifacts_bucket_arn`.

## Lambda deploy role

`pawly-prd-lambda-deploy-role` is only for deploying the API zip. It is separate from `pawly-prd-lambda-role`, which the running function uses for logs, DynamoDB, and health checks.

GitHub Actions can assume the deploy role through OIDC. The trust policy allows only:

- audience `sts.amazonaws.com`
- subject `repo:marcusfreitasantos@67168606/pawly-api@1514423243:ref:refs/heads/main`

That subject matches `pawly-api` on `main`, including `workflow_dispatch` from `main`. Pull requests cannot assume the role.

The role can:

- `s3:ListBucket` on `pawly-prd-lambda-artifacts`
- `s3:GetObject` and `s3:PutObject` on objects in that bucket
- `lambda:UpdateFunctionCode`, `lambda:GetFunction`, and `lambda:GetFunctionConfiguration` on `pawly-prd-api`

`s3:GetObject` is required because `UpdateFunctionCode` reads the zip from S3 with the caller credentials.

No IAM user and no static access key are created here.

The current `pawly-api` workflow still authenticates with `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` and does not request `id-token: write`. After this role exists, that workflow must switch to OIDC (`role-to-assume` and `id-token: write`) before it can use `pawly-prd-lambda-deploy-role`. This module does not change the workflow.

Outputs: `lambda_deploy_role_name`, `lambda_deploy_role_arn`.

## Games bucket

`pawly-prd-games` stores published HTML game zips at `{id}/{version}.zip`. ACLs stay blocked. The bucket policy allows public `s3:GetObject` only on `*/*.zip`. Public `s3:ListBucket` is not granted.

The public URL is `https://pawly-prd-games.s3.sa-east-1.amazonaws.com/{id}/{version}.zip`.

Outputs: `games_bucket_name`, `games_bucket_arn`.

## Games deploy role

`pawly-prd-games-deploy-role` is only for publishing game packages from `pawly-games`. It is separate from `pawly-prd-lambda-deploy-role` and does not use `pawly-prd-lambda-artifacts`.

GitHub Actions can assume the role through OIDC. The trust policy allows only:

- audience `sts.amazonaws.com`
- subject `repo:marcusfreitasantos@67168606/pawly-games@1521384219:ref:refs/heads/main`

That subject matches `pawly-games` on `main`, including `workflow_dispatch` from `main`. Pull requests cannot assume the role.

The role can:

- `s3:PutObject` on objects in `pawly-prd-games`
- `dynamodb:PutItem` on `pawly-games`

No IAM user and no static access key are created here.

Outputs: `games_deploy_role_name`, `games_deploy_role_arn`.

## Commands

```bash
cd PAWLY
cp prd.tfvars.example prd.tfvars
terraform init
terraform plan -var-file=prd.tfvars -out=tfplan
```

Do not apply from this change set unless you intend to create production resources. This repository change does not apply Terraform and does not configure a remote backend. State stays local in `PAWLY/terraform.tfstate`.

`prd.tfvars` is gitignored. `prd.tfvars.example` has no secrets.
