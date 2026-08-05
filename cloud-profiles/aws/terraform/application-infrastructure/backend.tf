terraform {
  backend "s3" {
    bucket = "CHANGE-ME-tfstate"
    key    = "application-infrastructure/terraform.tfstate"

    use_lockfile = true
  }
}
