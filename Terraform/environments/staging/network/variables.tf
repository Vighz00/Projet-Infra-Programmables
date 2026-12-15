variable "project" {
  description = "Nom du projet, utilise comme prefixe des ressources"
  type        = string
}

variable "env" {
  description = "Environnement : dev, staging ou prod"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env doit valoir dev, staging ou prod."
  }
}

variable "region" {
  description = "Region AWS"
  type        = string
}

variable "vpc_cidr" {
  description = "Plage CIDR du VPC (un /16)"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr doit etre un CIDR valide, ex : 10.10.0.0/16."
  }
}

variable "azs" {
  description = "Zones de disponibilite qu'on utilise"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "single_nat_gateway" {
  description = "true = une seule NAT partagee, false = une NAT par zone"
  type        = bool
}
