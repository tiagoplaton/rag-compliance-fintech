resource "aws_kms_key" "dept_keys" {
  for_each = toset(var.departments)

  description             = "Chave KMS para departamento ${each.key}"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM policies"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow Lambda access"
        Effect = "Allow"
        Principal = {
          AWS = var.lambda_role_arn
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "kms:EncryptionContext:department" = each.key
          }
        }
      }
    ]
  })
}

resource "aws_kms_alias" "dept_keys" {
  for_each = toset(var.departments)

  name          = "alias/${var.project_name}-${each.key}-${var.environment}"
  target_key_id = aws_kms_key.dept_keys[each.key].key_id
}