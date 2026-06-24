output "user_pool_ids" {
  value = { for dept, pool in aws_cognito_user_pool.dept_pools : dept => pool.id }
}

output "user_pool_arns" {
  value = { for dept, pool in aws_cognito_user_pool.dept_pools : dept => pool.arn }
}

output "client_ids" {
  value = { for dept, client in aws_cognito_user_pool_client.dept_clients : dept => client.id }
}