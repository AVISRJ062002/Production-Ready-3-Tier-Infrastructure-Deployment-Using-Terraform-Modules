variable "project_name" {
  description = "Project name used as the prefix for resources."
  type        = string
  default     = "terraform-3tier"
}

variable "environment" {
  description = "Environment name used in tags and resource names."
  type        = string
  default     = "prod"
}

variable "aws_region" {
  description = "AWS region where resources will be deployed."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the custom VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Two public subnet CIDR blocks for the web tier."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDR blocks are required."
  }
}

variable "app_private_subnet_cidrs" {
  description = "Two private subnet CIDR blocks for the application tier."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]

  validation {
    condition     = length(var.app_private_subnet_cidrs) == 2
    error_message = "Exactly two private app subnet CIDR blocks are required."
  }
}

variable "db_private_subnet_cidrs" {
  description = "Two private subnet CIDR blocks for the database tier."
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]

  validation {
    condition     = length(var.db_private_subnet_cidrs) == 2
    error_message = "Exactly two private database subnet CIDR blocks are required."
  }
}

variable "web_instance_type" {
  description = "EC2 instance type for the web tier."
  type        = string
  default     = "t3.micro"
}

variable "app_instance_type" {
  description = "EC2 instance type for the application tier."
  type        = string
  default     = "t3.micro"
}

variable "web_root_volume_size" {
  description = "Root volume size in GiB for the web tier instance."
  type        = number
  default     = 10
}

variable "app_root_volume_size" {
  description = "Root volume size in GiB for the app tier instance."
  type        = number
  default     = 10
}

variable "web_ingress_cidr_blocks" {
  description = "CIDR blocks allowed to reach the web tier on ports 80 and 443."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "app_port" {
  description = "Backend application port exposed by the private app instance."
  type        = number
  default     = 8080
}

variable "db_name" {
  description = "Initial MySQL database name."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Master username for the RDS instance."
  type        = string
  default     = "adminuser"
}

variable "db_password" {
  description = "Master password for the RDS instance. Set this via TF_VAR_db_password or a local tfvars file."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class for MySQL."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Initial storage allocation for MySQL in GiB."
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum autoscaled storage allocation for MySQL in GiB."
  type        = number
  default     = 100
}

variable "db_engine_version" {
  description = "Optional MySQL engine version. Leave null to use the AWS default supported version."
  type        = string
  default     = null
}

variable "db_port" {
  description = "Port used by the MySQL database."
  type        = number
  default     = 3306
}

variable "db_multi_az" {
  description = "Whether to deploy the RDS instance as Multi-AZ."
  type        = bool
  default     = false
}

variable "db_backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
  default     = 7
}

variable "db_backup_window" {
  description = "Preferred backup window for the database."
  type        = string
  default     = "03:00-04:00"
}

variable "db_maintenance_window" {
  description = "Preferred maintenance window for the database."
  type        = string
  default     = "Sun:04:30-Sun:05:30"
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot on destroy. Set to false for stronger production safety."
  type        = bool
  default     = true
}

variable "db_final_snapshot_identifier" {
  description = "Final snapshot identifier used when db_skip_final_snapshot is false."
  type        = string
  default     = null
}

variable "db_deletion_protection" {
  description = "Enable deletion protection for the database."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags applied to all resources."
  type        = map(string)
  default = {
    Owner      = "DevOps"
    Repository = "terraform-3tier"
    CostCenter = "shared-services"
  }
}
