output "vpc_id" {
  description = "ID of the custom VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = aws_subnet.public[*].id
}

output "app_private_subnet_ids" {
  description = "IDs of the application private subnets."
  value       = aws_subnet.app_private[*].id
}

output "db_private_subnet_ids" {
  description = "IDs of the database private subnets."
  value       = aws_subnet.db_private[*].id
}
