# Node App Instance Role

data "aws_iam_policy_document" "nodeApp_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "nodeApp" {
  name               = "${var.environment}-nodeApp-role"
  assume_role_policy = data.aws_iam_policy_document.nodeApp_assume.json
}

data "aws_iam_policy_document" "nodeApp" {
  statement {
    sid     = "SecretsManager"
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      aws_secretsmanager_secret.config.arn,
      aws_secretsmanager_secret_version.config.arn
    ]
  }

  statement {
    sid     = "CloudWatchLogs"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      "arn:aws:logs:${var.aws_region}:*:log-group:/app/${var.app_name}:*",
      "arn:aws:logs:${var.aws_region}:*:log-group:/app/${var.app_name}"
    ]
  }

  statement {
    sid     = "S3GetObject"
    actions = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/*"]
  }
}

resource "aws_iam_role_policy" "nodeApp" {
  name   = "${var.environment}-nodeApp-policy"
  role   = aws_iam_role.nodeApp.id
  policy = data.aws_iam_policy_document.nodeApp.json
}

resource "aws_iam_instance_profile" "nodeApp" {
  name = "${var.environment}-nodeApp-profile"
  role = aws_iam_role.nodeApp.name
}

# Deploy Role (GitHub Actions with long-lived AWS credentials)

data "aws_iam_policy_document" "deploy_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.aws_account_id}:root"]
    }
  }
}

resource "aws_iam_role" "deploy" {
  name               = "${var.environment}-deploy-role"
  assume_role_policy = data.aws_iam_policy_document.deploy_assume.json
}

data "aws_iam_policy_document" "deploy" {
  statement {
    sid     = "SSM"
    actions = [
      "ssm:SendCommand",
      "ssm:GetCommandInvocation"
    ]
    resources = ["arn:aws:ssm:${var.aws_region}:*:instance/*"]
  }

  statement {
    sid     = "EC2Describe"
    actions = [
      "ec2:DescribeInstances",
      "ec2:DescribeInstanceStatus"
    ]
    resources = ["*"]
  }

  statement {
    sid     = "S3Deploy"
    actions = ["s3:PutObject", "s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/*"]
  }

  statement {
    sid     = "SecretsManager"
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      aws_secretsmanager_secret.config.arn,
      aws_secretsmanager_secret_version.config.arn
    ]
  }

  statement {
    sid     = "ALBManagement"
    actions = [
      "elasticloadbalancing:DescribeTargetHealth",
      "elasticloadbalancing:DescribeTargetGroups"
    ]
    resources = ["arn:aws:elasticloadbalancing:${var.aws_region}:${var.aws_account_id}:*"]
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "${var.environment}-deploy-policy"
  role   = aws_iam_role.deploy.id
  policy = data.aws_iam_policy_document.deploy.json
}
