# Pas de variables possibles dans le bloc backend

terraform {
  backend "s3" {
    bucket       = "heh-tfstate-dev-vighz"
    key          = "network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
