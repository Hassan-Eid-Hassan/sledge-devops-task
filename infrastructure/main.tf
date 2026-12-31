terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Local backend (switch to S3 + DynamoDB for remote state in production)
  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "aws" {
  region = var.aws_region

  # Skip credential validation during plan (no real AWS creds locally)
  skip_metadata_api_check      = true
  skip_region_validation       = true
  skip_credentials_validation  = var.skip_creds
  skip_requesting_account_id   = var.skip_creds
}
