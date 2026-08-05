output "state_bucket_name" {
  value       = google_storage_bucket.state.name
  description = "Terraform state を置く GCS バケット名"
}
