# Sledge Node App Infrastructure as Code

A minimal Node.js/Express app deployed on AWS with Terraform IaC and GitHub Actions CI/CD.

## Project Structure

```
├── app/                          # Express app
│   ├── server.js
│   ├── package.json
│   ├── tests/
│   │   └── server.test.js
│   └── .eslintrc.json
├── infrastructure/               # Terraform IaC
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── iam.tf
│   ├── vpc.tf
│   ├── ec2.tf
│   ├── alb.tf
│   ├── s3.tf
│   ├── secrets.tf
│   ├── cloudwatch.tf
│   └── terraform.tfvars.example
├── .github/workflows/cicd.yml    # CI/CD pipeline
├── .gitignore
└── README.md
```

## Quick Start

### 1. Run the app and tests locally

```bash
cd app
npm install
npm test
npm run lint
```

### 2. Terraform plan (no real AWS needed)

```bash
cd infrastructure
terraform init
AWS_ACCESS_KEY_ID=dummy AWS_SECRET_ACCESS_KEY=dummy \
  terraform plan -var="skip_creds=true" \
                 -var="config_secret_value=placeholder" \
                 -var="creds_secret_value=placeholder" \
                 -var="aws_account_id=000000000000" \
                 -var="ami_id=ami-0c55b159cbfafe1f0" \
                 -no-color
```

![Terraform plan](terraform-plan.png)

### 3. Reproduce a clean plan

```bash
cd infrastructure
rm -rf .terraform terraform.tfstate*
terraform init
AWS_ACCESS_KEY_ID=dummy AWS_SECRET_ACCESS_KEY=dummy terraform plan -var="skip_creds=true" -var="config_secret_value=placeholder" -var="creds_secret_value=placeholder" -var="aws_account_id=000000000000" -var="ami_id=ami-0c55b159cbfafe1f0" > terraform-plan.txt
```

## What to Set Up Before Real Deployment

### AWS Side

| Step | Action |
|------|--------|
| 1 | Create an IAM user for CI/CD with programmatic access, attach a policy that allows `sts:AssumeRole` on the deploy role |
| 2 | Save the access key and secret key as GitHub secrets (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`) |
| 3 | Update `variables.tf` → `aws_account_id` with your real AWS account ID |
| 4 | Create 2 secrets in Secrets Manager |
| | `aws secretsmanager create-secret --name sledge-nodeApp/config --secret-string '{"APP_NAME":"sledge-nodeApp","PORT":"3000"}'` |
| | `aws secretsmanager create-secret --name sledge-nodeApp/creds --secret-string '{"JWT_SECRET":"...","API_KEY":"..."}'` |
| 5 | Subscribe to the SNS topic for alerts |

### GitHub Secrets

| Secret | Value |
|--------|-------|
| `AWS_ACCESS_KEY_ID` | CI/CD IAM user access key |
| `AWS_SECRET_ACCESS_KEY` | CI/CD IAM user secret key |
| `AWS_ACCOUNT_ID` | Your AWS account ID |
| `AWS_DEPLOY_ROLE_ARN` | From Terraform output `deploy_role_arn` |
| `AWS_REGION` | e.g. `us-east-1` |
| `AWS_S3_BUCKET` | From Terraform output `s3_bucket_arn` |
| `EC2_INSTANCE_ID` | From Terraform output (after apply) |

## IAM Roles

### nodeApp-role (EC2 instance)

| Statement | Actions | Resources |
|-----------|---------|-----------|
| SecretsManager | `secretsmanager:GetSecretValue` | `sledge-nodeApp/config` secret only |
| CloudWatchLogs | `logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents` | `/app/sledge-nodeApp:*` log group only |
| S3GetObject | `s3:GetObject` | `${bucket.arn}/*` only |

### deploy-role (GitHub Actions CI/CD)

| Statement | Actions | Resources |
|-----------|---------|-----------|
| SSM | `ssm:SendCommand`, `ssm:GetCommandInvocation` | `arn:aws:ssm:${region}:*:instance/*` |
| EC2Describe | `ec2:DescribeInstances`, `ec2:DescribeInstanceStatus` | `*` |
| S3Deploy | `s3:PutObject`, `s3:GetObject` | `${bucket.arn}/*` |
| SecretsManager | `secretsmanager:GetSecretValue` | `sledge-nodeApp/config` secret only |
| ALBManagement | `elasticloadbalancing:DescribeTargetHealth`, `elasticloadbalancing:DescribeTargetGroups` | `${region}:${account_id}:*` |