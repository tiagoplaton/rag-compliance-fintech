variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "departments" {
  type    = list(string)
  default = ["juridico", "compliance", "financeiro"]
}

variable "account_id" {
  type = string
}

variable "lambda_role_arn" {
  type = string
}