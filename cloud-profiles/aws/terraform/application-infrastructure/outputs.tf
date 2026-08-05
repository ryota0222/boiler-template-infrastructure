output "account_id" {
  value       = data.aws_caller_identity.current.account_id
  description = "リソースを作成した AWS アカウント ID"
}
