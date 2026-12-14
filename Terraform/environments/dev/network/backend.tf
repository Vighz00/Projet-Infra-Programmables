# State du composant "network" de dev, stocke dans S3.
# Le bloc backend n'accepte pas de variables => les valeurs sont ecrites en dur.
# C'est la seule chose qui change (avec le tfvars) entre les 3 environements 

terraform {
  backend "s3" {
    bucket       = "heh-tfstate-dev-vighz"
    key          = "network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true # state chiffre dans le bucket
    use_lockfile = true # Verrou de fichier S3 pour pas que plusieurs personnes
                        # Modifient le fichier en même temps 
  }
}
