variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "query_function_name" {
  type = string
}

variable "query_function_invoke_arn" {
  type = string
}

variable "user_pool_arns" {
  type = map(string)
}