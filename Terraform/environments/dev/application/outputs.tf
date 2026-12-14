output "instance_public_dns" {
  description = "Nom du DNS public de l'instance EC2"
  value       = module.application.public_dns
}

output "instance_public_ip" {
  description = "IP publique de l'instance EC2"
  value       = module.application.public_ip
}

output "url" {
  description = "Adresse du site"
  value       = "http://${module.application.public_dns}"
}
