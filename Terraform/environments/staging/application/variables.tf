variable "project" {
  description = "Nom du projet"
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

variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
}

variable "state_bucket" {
  description = "Bucket S3 contenant le state du composant network"
  type        = string
}
