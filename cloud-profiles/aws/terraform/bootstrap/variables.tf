variable "state_bucket_name" {
  type        = string
  description = "Terraform state を置く S3 バケット名。backend.tf の bucket と同じ値にする"
}

variable "state_retention_days" {
  type        = number
  description = "state の非現行バージョンを保持する日数"
  default     = 90
}
