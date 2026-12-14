variable "project" {
  description = "Nom du projet (prefixe des ressources)"
  type        = string
}

variable "env" {
  description = "Environnement : dev, staging ou prod"
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
}

variable "vpc_id" {
  description = "ID du VPC (fourni par le composant network)"
  type        = string
}

variable "subnet_id" {
  description = "ID du sous-reseau public ou placer l'instance"
  type        = string
}
