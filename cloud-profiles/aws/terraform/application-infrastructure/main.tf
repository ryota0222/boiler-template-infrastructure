terraform {
  required_version = "~> 1.15.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# TODO: AWS_REGION を .mise.local.toml に設定する。provider と backend が同じ値を読む
provider "aws" {}

data "aws_caller_identity" "current" {}
