variable "project_name" {
  description = "Project name used in resource names."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the web instance is deployed."
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID used by the web instance."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the web tier."
  type        = string
}

variable "root_volume_size" {
  description = "Root volume size in GiB for the web instance."
  type        = number
}

variable "web_ingress_cidr_blocks" {
  description = "CIDR blocks allowed to access ports 80 and 443."
  type        = list(string)
}

variable "tags" {
  description = "Common tags applied to module resources."
  type        = map(string)
}
