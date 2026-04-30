# Core deployment settings
project_name = "terraform-3tier"
environment  = "prod"
aws_region   = "us-east-1"

# Network layout
vpc_cidr                 = "10.0.0.0/16"
public_subnet_cidrs      = ["10.0.1.0/24", "10.0.2.0/24"]
app_private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
db_private_subnet_cidrs  = ["10.0.21.0/24", "10.0.22.0/24"]

# Compute sizing
web_instance_type    = "t3.micro"
app_instance_type    = "t3.micro"
web_root_volume_size = 10
app_root_volume_size = 10

# Database sizing
db_name                  = "appdb"
db_username              = "adminuser"
db_instance_class        = "db.t3.micro"
db_allocated_storage     = 20
db_max_allocated_storage = 100
db_multi_az              = false
# This account currently enforces a lower RDS backup retention cap.
# Increase this after upgrading the account plan if needed.
db_backup_retention_period = 1
db_skip_final_snapshot     = true
db_deletion_protection     = false

# Security note:
# Intentionally do not store db_password in source control.
# Provide it securely before apply, for example:
#   $env:TF_VAR_db_password = "ReplaceWithAStrongPassword123!"

tags = {
  Owner      = "YourName"
  Repository = "terraform-3tier"
  CostCenter = "portfolio"
}
