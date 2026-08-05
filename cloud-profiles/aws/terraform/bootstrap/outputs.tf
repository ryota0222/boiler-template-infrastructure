output "state_bucket_name" {
  value       = aws_s3_bucket.state.bucket
  description = "Terraform state を置く S3 バケット名"
}
