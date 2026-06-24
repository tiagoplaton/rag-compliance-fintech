terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

module "auth" {
  source = "./modules/auth"

  project_name = var.project_name
  environment  = var.environment
  departments  = var.departments
}

module "ai" {
  source = "./modules/ai"

  project_name          = var.project_name
  environment           = var.environment
  aws_region            = var.aws_region
  documents_bucket_name = "${var.project_name}-documents-${var.environment}"
  documents_bucket_arn  = "arn:aws:s3:::${var.project_name}-documents-${var.environment}"
  audit_bucket_name     = "${var.project_name}-audit-${var.environment}"
  audit_bucket_arn      = "arn:aws:s3:::${var.project_name}-audit-${var.environment}"
  embeddings_table_name = "${var.project_name}-embeddings-${var.environment}"
  embeddings_table_arn  = "arn:aws:dynamodb:${var.aws_region}:${data.aws_caller_identity.current.account_id}:table/${var.project_name}-embeddings-${var.environment}"
}

module "security" {
  source = "./modules/security"

  project_name    = var.project_name
  environment     = var.environment
  departments     = var.departments
  account_id      = data.aws_caller_identity.current.account_id
  lambda_role_arn = module.ai.lambda_role_arn
}

module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
  kms_key_arn  = module.security.kms_key_arns["juridico"]
}

module "api" {
  source = "./modules/api"

  project_name              = var.project_name
  environment               = var.environment
  query_function_name       = module.ai.query_function_name
  query_function_invoke_arn = module.ai.query_function_invoke_arn
  user_pool_arns            = module.auth.user_pool_arns
}