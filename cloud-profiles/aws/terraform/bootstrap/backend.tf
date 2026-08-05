terraform {
  backend "s3" {
    bucket = "CHANGE-ME-tfstate"
    key    = "bootstrap/terraform.tfstate"

    use_lockfile = true
  }
}
