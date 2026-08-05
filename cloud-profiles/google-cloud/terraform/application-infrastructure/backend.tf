terraform {
  backend "gcs" {
    bucket = "CHANGE-ME-tfstate"
    prefix = "application-infrastructure"
  }
}
