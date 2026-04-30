output "vpc_id" {
  description = "ID of the custom VPC."
  value       = module.vpc.vpc_id
}

output "web_public_ip" {
  description = "Public IP address of the web tier EC2 instance."
  value       = module.web.public_ip
}

output "web_public_dns" {
  description = "Public DNS name of the web tier EC2 instance."
  value       = module.web.public_dns
}

output "web_http_url" {
  description = "HTTP URL for the web tier."
  value       = module.web.http_url
}

output "web_https_url" {
  description = "HTTPS URL for the web tier."
  value       = module.web.https_url
}

output "app_private_ip" {
  description = "Private IP address of the application tier EC2 instance."
  value       = module.app.private_ip
}

output "rds_endpoint" {
  description = "Endpoint of the RDS MySQL instance."
  value       = module.db.endpoint
}

output "rds_port" {
  description = "Port exposed by the RDS MySQL instance."
  value       = module.db.port
}
