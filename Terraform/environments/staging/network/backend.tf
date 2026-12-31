# Pas de variables possibles dans le bloc backend

terraform {
  backend "s3" {
    bucket       = "heh-tfstate-staging-vighz"
    key          = "network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
