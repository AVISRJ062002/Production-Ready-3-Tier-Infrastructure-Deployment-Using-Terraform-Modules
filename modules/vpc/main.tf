locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-vpc"
    Tier = "network"
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-igw"
    Tier = "network"
  })
}

resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name       = format("%s-public-subnet-%02d", local.name_prefix, count.index + 1)
    Tier       = "web"
    Visibility = "public"
  })
}

resource "aws_subnet" "app_private" {
  count = length(var.app_private_subnet_cidrs)

  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.app_private_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name       = format("%s-app-private-subnet-%02d", local.name_prefix, count.index + 1)
    Tier       = "app"
    Visibility = "private"
  })
}

resource "aws_subnet" "db_private" {
  count = length(var.db_private_subnet_cidrs)

  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.db_private_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name       = format("%s-db-private-subnet-%02d", local.name_prefix, count.index + 1)
    Tier       = "db"
    Visibility = "private"
  })
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-nat-eip"
    Tier = "network"
  })
}

resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  depends_on = [aws_internet_gateway.this]

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-nat-gateway"
    Tier = "network"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-public-rt"
    Tier = "web"
  })
}

resource "aws_route_table" "app_private" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-app-private-rt"
    Tier = "app"
  })
}

resource "aws_route_table" "db_private" {
  vpc_id = aws_vpc.this.id

  # Database subnets stay isolated and do not receive a default internet route.
  tags = merge(var.tags, {
    Name = "${local.name_prefix}-db-private-rt"
    Tier = "db"
  })
}

resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "app_private" {
  count = length(aws_subnet.app_private)

  subnet_id      = aws_subnet.app_private[count.index].id
  route_table_id = aws_route_table.app_private.id
}

resource "aws_route_table_association" "db_private" {
  count = length(aws_subnet.db_private)

  subnet_id      = aws_subnet.db_private[count.index].id
  route_table_id = aws_route_table.db_private.id
}
