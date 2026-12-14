# Module "application" : security group + instance EC2 Nginx.
# Ne contient aucune valeur propre a un environnement : tout arrive
# par les variables (reutilise tel quel par dev, staging et prod).

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

locals {
  name = "${var.project}-${var.env}" # ex : heh-dev
}

# Derniere AMI Amazon Linux 2023 (x86_64), lue dans le SSM Parameter Store :
# pas d'ID d'AMI en dur (il change selon la region et dans le temps).
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Pare-feu de l'instance : HTTP entrant uniquement (pas de SSH), sortant libre
resource "aws_security_group" "web" {
  name        = "${local.name}-web-sg"
  description = "HTTP entrant uniquement"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP depuis Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Tout le trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name}-web-sg"
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.web.id]

  # Le module VPC ne donne pas d'IP publique automatique (v5+) : on la demande ici
  associate_public_ip_address = true

  # Script de demarrage : installe Nginx et ecrit la page "<projet> - <env>"
  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    project = var.project
    env     = var.env
  })
  user_data_replace_on_change = true # modifier le script = recreer l'instance

  # IMDSv2 obligatoire (protection des metadonnees de l'instance)
  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "${local.name}-web"
  }
}
