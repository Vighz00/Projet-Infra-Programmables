terraform {
  backend "s3" {
    bucket       = "heh-tfstate-dev-vighz"
    key          = "application/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
