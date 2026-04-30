output "instance_id" {
  description = "ID of the application tier EC2 instance."
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Private IP address of the application tier instance."
  value       = aws_instance.this.private_ip
}

output "security_group_id" {
  description = "Security group ID of the application tier."
  value       = aws_security_group.this.id
}
