resource "aws_s3_bucket" "documents" {
  bucket = "${var.project_name}-documents-${var.environment}"
}

resource "aws_s3_bucket_versioning" "documents" {
  bucket = aws_s3_bucket.documents.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "documents" {
  bucket = aws_s3_bucket.documents.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

resource "aws_s3_bucket" "audit" {
  bucket = "${var.project_name}-audit-${var.environment}"
}

resource "aws_dynamodb_table" "embeddings" {
  name         = "${var.project_name}-embeddings-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "dept_doc_id"
  range_key    = "chunk_id"

  attribute {
    name = "dept_doc_id"
    type = "S"
  }

  attribute {
    name = "chunk_id"
    type = "S"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }
}
