# AWS Secrets Manager
# 1- nodeApp/config for app configuration
# 2- nodeApp/creds for app credentials

resource "aws_kms_key" "main" {
  description             = "KMS key for Node App secrets"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.environment}-sledge-secrets"
  target_key_id = aws_kms_key.main.key_id
}

# config
resource "aws_secretsmanager_secret" "config" {
  name                    = "${var.secret_prefix}config"
  description             = "Configuration for ${var.app_name}"
  kms_key_id              = aws_kms_key.main.arn
  recovery_window_in_days = 30
}

resource "aws_secretsmanager_secret_version" "config" {
  secret_id     = aws_secretsmanager_secret.config.id
  secret_string = var.config_secret_value
}

# credentials
resource "aws_secretsmanager_secret" "creds" {
  name                    = "${var.secret_prefix}creds"
  description             = "Credentials for ${var.app_name}"
  kms_key_id              = aws_kms_key.main.arn
  recovery_window_in_days = 30
}

resource "aws_secretsmanager_secret_version" "creds" {
  secret_id     = aws_secretsmanager_secret.creds.id
  secret_string = var.creds_secret_value
}
