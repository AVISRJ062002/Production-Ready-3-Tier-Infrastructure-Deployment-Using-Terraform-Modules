data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)

  common_tags = merge(
    {
      Project      = var.project_name
      Environment  = var.environment
      ManagedBy    = "Terraform"
      Architecture = "3-tier"
    },
    var.tags
  )
}

module "vpc" {
  source = "./modules/vpc"

  project_name             = var.project_name
  environment              = var.environment
  vpc_cidr                 = var.vpc_cidr
  availability_zones       = local.availability_zones
  public_subnet_cidrs      = var.public_subnet_cidrs
  app_private_subnet_cidrs = var.app_private_subnet_cidrs
  db_private_subnet_cidrs  = var.db_private_subnet_cidrs
  tags                     = local.common_tags
}

module "web" {
  source = "./modules/web"

  project_name            = var.project_name
  environment             = var.environment
  vpc_id                  = module.vpc.vpc_id
  public_subnet_id        = module.vpc.public_subnet_ids[0]
  instance_type           = var.web_instance_type
  root_volume_size        = var.web_root_volume_size
  web_ingress_cidr_blocks = var.web_ingress_cidr_blocks
  tags                    = local.common_tags
}

module "app" {
  source = "./modules/app"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  private_subnet_id     = module.vpc.app_private_subnet_ids[0]
  instance_type         = var.app_instance_type
  root_volume_size      = var.app_root_volume_size
  app_port              = var.app_port
  web_security_group_id = module.web.security_group_id
  tags                  = local.common_tags
}

module "db" {
  source = "./modules/db"

  project_name             = var.project_name
  environment              = var.environment
  vpc_id                   = module.vpc.vpc_id
  db_subnet_ids            = module.vpc.db_private_subnet_ids
  app_security_group_id    = module.app.security_group_id
  db_name                  = var.db_name
  db_username              = var.db_username
  db_password              = var.db_password
  db_instance_class        = var.db_instance_class
  db_allocated_storage     = var.db_allocated_storage
  db_max_allocated_storage = var.db_max_allocated_storage
  db_engine_version        = var.db_engine_version
  db_port                  = var.db_port
  db_multi_az              = var.db_multi_az
  db_backup_retention      = var.db_backup_retention_period
  db_backup_window         = var.db_backup_window
  db_maintenance_window    = var.db_maintenance_window
  db_skip_final_snapshot   = var.db_skip_final_snapshot
  db_final_snapshot_id     = var.db_final_snapshot_identifier
  db_deletion_protection   = var.db_deletion_protection
  tags                     = local.common_tags
}
