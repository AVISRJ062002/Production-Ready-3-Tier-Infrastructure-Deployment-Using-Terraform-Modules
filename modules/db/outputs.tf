output "db_instance_id" {
  description = "ID of the RDS MySQL instance."
  value       = aws_db_instance.this.id
}

output "endpoint" {
  description = "Endpoint of the RDS MySQL instance."
  value       = aws_db_instance.this.endpoint
}

output "port" {
  description = "Port exposed by the RDS MySQL instance."
  value       = aws_db_instance.this.port
}

output "security_group_id" {
  description = "Security group ID of the database tier."
  value       = aws_security_group.this.id
}
