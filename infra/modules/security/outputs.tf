output "kms_key_arns" {
  value = { for dept, key in aws_kms_key.dept_keys : dept => key.arn }
}

output "kms_key_ids" {
  value = { for dept, key in aws_kms_key.dept_keys : dept => key.key_id }
}