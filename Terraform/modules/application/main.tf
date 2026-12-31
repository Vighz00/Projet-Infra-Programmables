terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

locals {
  name = "${var.project}-${var.env}"
}

# Derniere AMI Amazon Linux 2023
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "web" {
  #checkov:skip=CKV_AWS_260:Serveur web public, HTTP 80 ouvert a tous exige par l'architecture
  #checkov:skip=CKV_AWS_382:Sortie libre exigee par l'architecture (dnf doit telecharger Nginx)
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
  #checkov:skip=CKV_AWS_88:IP publique exigee, l'instance est le serveur web expose sur Internet
  #checkov:skip=CKV2_AWS_41:Aucun appel a l'API AWS depuis l'instance, et IAM restreint dans le Learner Lab
  #checkov:skip=CKV_AWS_126:Monitoring detaille payant, inutile pour un environnement de test
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.web.id]

  associate_public_ip_address = true

  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    project = var.project
    env     = var.env
  })
  user_data_replace_on_change = true

  ebs_optimized = true

  root_block_device {
    encrypted = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "${local.name}-web"
  }
}
