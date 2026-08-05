variable "project_id" {
  type        = string
  description = "既存 Google Cloud プロジェクトの ID"
}

variable "region" {
  type        = string
  description = "provider の既定リージョンと、state バケットのロケーション"
}

variable "state_bucket_name" {
  type        = string
  description = "Terraform state を置く GCS バケット名。backend.tf の bucket と同じ値にする"
}

variable "state_retention_versions" {
  type        = number
  description = "state バケットで保持する非現行世代の数"
  default     = 10
}
