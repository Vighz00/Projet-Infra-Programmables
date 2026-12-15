# State du composant "application" de staging : meme bucket que pour "network"
# MAAAAAAAIIIISSSSSS une cle differente (un fichier d'etat par composant)

# Si jamais tu sais pas le jour de la présentation : fichier d'état =
# Fichier qui permet a Terraform de garder en mémoire l'état instant T de son infra

terraform {
  backend "s3" {
    bucket       = "heh-tfstate-staging-vighz"
    key          = "application/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
