output "instance_id" {
  description = "ID de l'instance EC2"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "IP publique de l'instance"
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "Nom DNS public de l'instance"
  value       = aws_instance.web.public_dns
}

output "security_group_id" {
  description = "ID du security group"
  value       = aws_security_group.web.id
}
