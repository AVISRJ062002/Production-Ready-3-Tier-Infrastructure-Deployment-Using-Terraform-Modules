variable "project_name" {
  description = "Project name used in resource names."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the database is deployed."
  type        = string
}

variable "db_subnet_ids" {
  description = "Private subnet IDs used by the RDS subnet group."
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Application tier security group allowed to reach the database."
  type        = string
}

variable "db_name" {
  description = "Initial MySQL database name."
  type        = string
}

variable "db_username" {
  description = "Master username for the RDS instance."
  type        = string
}

variable "db_password" {
  description = "Master password for the RDS instance."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
}

variable "db_allocated_storage" {
  description = "Initial storage size in GiB."
  type        = number
}

variable "db_max_allocated_storage" {
  description = "Maximum autoscaled storage size in GiB."
  type        = number
}

variable "db_engine_version" {
  description = "Optional MySQL engine version."
  type        = string
  default     = null
}

variable "db_port" {
  description = "Port exposed by the database."
  type        = number
}

variable "db_multi_az" {
  description = "Whether to deploy the database in Multi-AZ."
  type        = bool
}

variable "db_backup_retention" {
  description = "Retention period for automated backups."
  type        = number
}

variable "db_backup_window" {
  description = "Preferred backup window."
  type        = string
}

variable "db_maintenance_window" {
  description = "Preferred maintenance window."
  type        = string
}

variable "db_skip_final_snapshot" {
  description = "Whether to skip the final snapshot during destroy."
  type        = bool
}

variable "db_final_snapshot_id" {
  description = "Optional final snapshot identifier."
  type        = string
  default     = null
}

variable "db_deletion_protection" {
  description = "Enable deletion protection for the RDS instance."
  type        = bool
}

variable "tags" {
  description = "Common tags applied to module resources."
  type        = map(string)
}
