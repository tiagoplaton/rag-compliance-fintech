variable "project_name" {
  type    = string
  default = "rag-compliance"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "departments" {
  type    = list(string)
  default = ["juridico", "compliance", "financeiro"]
}