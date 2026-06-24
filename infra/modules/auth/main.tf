resource "aws_cognito_user_pool" "dept_pools" {
  for_each = toset(var.departments)

  name = "${var.project_name}-${each.key}-${var.environment}"

  password_policy {
    minimum_length    = 8
    require_uppercase = true
    require_numbers   = true
  }

  schema {
    name                = "department"
    attribute_data_type = "String"
    mutable             = false
    required            = false

    string_attribute_constraints {
      min_length = 1
      max_length = 50
    }
  }
}

resource "aws_cognito_user_pool_client" "dept_clients" {
  for_each = toset(var.departments)

  name         = "${var.project_name}-${each.key}-client-${var.environment}"
  user_pool_id = aws_cognito_user_pool.dept_pools[each.key].id

  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH"
  ]
}
