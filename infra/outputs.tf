output "api_url" {
  value = module.api.api_url
}

output "documents_bucket" {
  value = module.storage.documents_bucket_name
}

output "audit_bucket" {
  value = module.storage.audit_bucket_name
}