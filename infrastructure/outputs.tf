output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "subnet_ids" {
  description = "IDs of the subnets"
  value       = [aws_subnet.main[*].id]
}

output "nodeApp_security_group_id" {
  description = "ID of the nodeApp security group"
  value       = aws_security_group.nodeApp.id
}

output "alb_dns_name" {
  description = "DNS name of the ALB"
  value       = aws_lb.nodeApp.dns_name
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.assets.arn
}

output "nodeApp_role_arn" {
  description = "ARN of the EC2 nodeApp role"
  value       = aws_iam_role.nodeApp.arn
}

output "deploy_role_arn" {
  description = "ARN of the deploy role"
  value       = aws_iam_role.deploy.arn
}

output "config_secret_arn" {
  description = "ARN of the config secret"
  value       = aws_secretsmanager_secret.config.arn
}

output "creds_secret_arn" {
  description = "ARN of the creds secret"
  value       = aws_secretsmanager_secret.creds.arn
}
