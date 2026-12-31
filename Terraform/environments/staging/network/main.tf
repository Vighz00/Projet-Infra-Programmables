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

locals {
  name = "${var.project}-${var.env}"

  # Sous-reseaux /24 calcules depuis vpc_cidr
  public_subnets  = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, 101 + i)]
  private_subnets = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, 1 + i)]
}

module "vpc" {
  #checkov:skip=CKV_TF_1:Module officiel du registry Terraform, version figee exactement (pas de source git)
  #checkov:skip=CKV2_AWS_12:Faux positif, le module reprend le SG par defaut du VPC sans aucune regle (tout est bloque)
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = local.name
  cidr = var.vpc_cidr
  azs  = var.azs

  public_subnets  = local.public_subnets
  private_subnets = local.private_subnets

  enable_dns_support   = true
  enable_dns_hostnames = true

  # true : 1 NAT partagee, false : 1 NAT par zone
  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway
}
