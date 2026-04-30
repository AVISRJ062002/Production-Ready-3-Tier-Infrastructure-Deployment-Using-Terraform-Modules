locals {
  name_prefix               = "${var.project_name}-${var.environment}"
  final_snapshot_identifier = coalesce(var.db_final_snapshot_id, "${local.name_prefix}-mysql-final")
}

resource "aws_security_group" "this" {
  name        = "${local.name_prefix}-db-sg"
  description = "Allow MySQL traffic only from the application tier."
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow MySQL from the application tier security group."
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
  }

  egress {
    description = "Allow outbound traffic required by RDS service management."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-db-sg"
    Tier = "db"
  })
}

resource "aws_db_subnet_group" "this" {
  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = var.db_subnet_ids

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-db-subnet-group"
    Tier = "db"
  })
}

resource "aws_db_instance" "this" {
  identifier                 = "${local.name_prefix}-mysql"
  engine                     = "mysql"
  engine_version             = var.db_engine_version
  instance_class             = var.db_instance_class
  allocated_storage          = var.db_allocated_storage
  max_allocated_storage      = var.db_max_allocated_storage
  storage_type               = "gp3"
  storage_encrypted          = true
  db_name                    = var.db_name
  username                   = var.db_username
  password                   = var.db_password
  port                       = var.db_port
  db_subnet_group_name       = aws_db_subnet_group.this.name
  vpc_security_group_ids     = [aws_security_group.this.id]
  publicly_accessible        = false
  multi_az                   = var.db_multi_az
  backup_retention_period    = var.db_backup_retention
  backup_window              = var.db_backup_window
  maintenance_window         = var.db_maintenance_window
  auto_minor_version_upgrade = true
  apply_immediately          = false
  deletion_protection        = var.db_deletion_protection
  skip_final_snapshot        = var.db_skip_final_snapshot
  final_snapshot_identifier  = var.db_skip_final_snapshot ? null : local.final_snapshot_identifier
  copy_tags_to_snapshot      = true

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-mysql"
    Tier = "db"
  })
}
