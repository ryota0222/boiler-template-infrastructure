terraform {
  backend "gcs" {
    bucket = "CHANGE-ME-tfstate"
    prefix = "bootstrap"
  }
}
