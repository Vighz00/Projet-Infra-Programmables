# State du composant "network" de dev, stocke dans S3.
# Le bloc backend n'accepte pas de variables : les valeurs sont ecrites en dur.
# C'est la seule chose qui change (avec le tfvars) entre dev, staging et prod.
terraform {
  backend "s3" {
    bucket       = "heh-tfstate-dev-vighz"
    key          = "network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true # state chiffre dans le bucket
    use_lockfile = true # verrou natif S3 (Terraform >= 1.10), pas besoin de DynamoDB
  }
}
