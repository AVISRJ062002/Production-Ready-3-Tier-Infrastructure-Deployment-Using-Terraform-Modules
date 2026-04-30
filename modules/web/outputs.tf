output "instance_id" {
  description = "ID of the web tier EC2 instance."
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Public IP address of the web tier instance."
  value       = aws_instance.this.public_ip
}

output "public_dns" {
  description = "Public DNS name of the web tier instance."
  value       = aws_instance.this.public_dns
}

output "http_url" {
  description = "HTTP URL for the web tier instance."
  value       = "http://${aws_instance.this.public_ip}"
}

output "https_url" {
  description = "HTTPS URL for the web tier instance."
  value       = "https://${aws_instance.this.public_ip}"
}

output "security_group_id" {
  description = "Security group ID of the web tier."
  value       = aws_security_group.this.id
}
