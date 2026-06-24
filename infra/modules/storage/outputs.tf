output "documents_bucket_name" {
  value = aws_s3_bucket.documents.bucket
}

output "documents_bucket_arn" {
  value = aws_s3_bucket.documents.arn
}

output "audit_bucket_name" {
  value = aws_s3_bucket.audit.bucket
}

output "audit_bucket_arn" {
  value = aws_s3_bucket.audit.arn
}

output "embeddings_table_name" {
  value = aws_dynamodb_table.embeddings.name
}

output "embeddings_table_arn" {
  value = aws_dynamodb_table.embeddings.arn
}
