variable "project_name" {
  description = "Project name used in resource names."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the app instance is deployed."
  type        = string
}

variable "private_subnet_id" {
  description = "Private subnet ID used by the application instance."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the app tier."
  type        = string
}

variable "root_volume_size" {
  description = "Root volume size in GiB for the app instance."
  type        = number
}

variable "app_port" {
  description = "Port exposed by the application tier."
  type        = number
}

variable "web_security_group_id" {
  description = "Web tier security group allowed to reach the application tier."
  type        = string
}

variable "tags" {
  description = "Common tags applied to module resources."
  type        = map(string)
}
