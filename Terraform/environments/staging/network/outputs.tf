# Ces sorties sont lues par le composant "application"
# via terraform_remote_state.

output "vpc_id" {
  description = "ID du VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR du VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs des sous-reseaux publics (us-east-1a, us-east-1b)"
  value       = module.vpc.public_subnets
}

output "private_subnet_ids" {
  description = "IDs des sous-reseaux prives (us-east-1a, us-east-1b)"
  value       = module.vpc.private_subnets
}

output "nat_public_ips" {
  description = "IP publiques des NAT Gateways"
  value       = module.vpc.nat_public_ips
}
