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

  # Tags poses automatiquement sur toutes les ressources creees
  default_tags {
    tags = {
      Project     = var.project
      Environment = var.env
      ManagedBy   = "terraform"
    }
  }
}

locals {
  name = "${var.project}-${var.env}" # ex : heh-dev

  # Sous-reseaux /24 calcules a partir du CIDR du VPC (rien en dur) :
  # publics  -> x.x.101.0/24, x.x.102.0/24
  # prives   -> x.x.1.0/24,   x.x.2.0/24
  public_subnets  = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, 101 + i)]
  private_subnets = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, 1 + i)]
}

# Module officiel : cree le VPC, les sous-reseaux, l'Internet Gateway,
# les NAT Gateways (+ Elastic IP) et toutes les tables de routage.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = local.name
  cidr = var.vpc_cidr
  azs  = var.azs

  public_subnets  = local.public_subnets
  private_subnets = local.private_subnets

  enable_dns_support   = true
  enable_dns_hostnames = true

  # true  -> 1 seule NAT partagee par les 2 zones (dev, staging)
  # false -> 1 NAT par zone (prod)
  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway
}
