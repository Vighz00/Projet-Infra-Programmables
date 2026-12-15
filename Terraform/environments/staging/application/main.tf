terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.env
      ManagedBy   = "terraform"
    }
  }
}

# Ressources 
# Lecture (modifie que dalle) de l'état du composant network
# pour recuperer l'ID du VPC et des sous-reseaux.
data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = var.state_bucket
    key    = "network/terraform.tfstate"
    region = var.region
  }

  # Valeurs de repli si le reseau n'est pas deploye (state vide apres un
  # destroy) : le plan de la CI reste possible. Un apply avec ces valeurs
  # echouerait cote AWS (IDs inexistants), donc rien de faux n'est cree.
  defaults = {
    vpc_id            = "vpc-00000000000000000"
    public_subnet_ids = ["subnet-00000000000000000"]
  }
}

module "application" {
  source = "../../../modules/application"

  project       = var.project
  env           = var.env
  instance_type = var.instance_type

  vpc_id    = data.terraform_remote_state.network.outputs.vpc_id
  subnet_id = data.terraform_remote_state.network.outputs.public_subnet_ids[0] # 1er public = us-east-1a
}
