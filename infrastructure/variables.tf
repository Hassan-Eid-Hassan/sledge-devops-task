variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "skip_creds" {
  description = "Skip credential validation for local plan"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "sledge-nodeApp"
}

variable "secret_prefix" {
  description = "Prefix for secret names"
  type        = string
  default     = "sledge-nodeApp/"
}

variable "config_secret_value" {
  description = "App config secret (e.g. APP_NAME, PORT)"
  type        = string
  default     = "{\"APP_NAME\":\"sledge-nodeApp\",\"PORT\":\"3000\"}"
  sensitive   = true
}

variable "creds_secret_value" {
  description = "App credentials secret (e.g. JWT_SECRET, API_KEY)"
  type        = string
  default     = "{\"JWT_SECRET\":\"CHANGE_ME\",\"API_KEY\":\"CHANGE_ME\"}"
  sensitive   = true
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "alarm_threshold" {
  description = "5xx error threshold"
  type        = number
  default     = 5
}

variable "alarm_period" {
  description = "Alarm evaluation period (seconds)"
  type        = number
  default     = 300
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
  default     = "CHANGE_ME_account_id"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance (Amazon Linux 2)"
  type        = string
  default     = "ami-0c55b159cbfafe1f0"
}
