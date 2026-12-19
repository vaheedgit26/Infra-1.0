# ----------------------------------------------
# Create Vpc
# ----------------------------------------------

resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(
    var.common_tags,
    {
      Name = local.vpc_name
    }
  )
}

# ------------------------------------------------
# Create internet gateway and attach it to vpc
# ------------------------------------------------

resource "aws_internet_gateway" "internet_gateway" {
  vpc_id = aws_vpc.vpc.id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-igw"
    }
  )
  depends_on = [aws_vpc.vpc]
}

# ----------------------------------------------
# Create public subnets
# ----------------------------------------------

resource "aws_subnet" "public" {
  count = var.public_subnet_cidr != null ? length(var.public_subnet_cidr) : 0
  
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.public_subnet_cidr[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-public-subnet-${local.azs[count.index]}"
    },
    var.eks_vpc_public_subnet_tags
  )
  depends_on = [aws_vpc.vpc]
}

# ----------------------------------------------
# create private subnets
# ----------------------------------------------

resource "aws_subnet" "private" {
  count = var.private_subnet_cidr != null ? length(var.private_subnet_cidr) : 0
  
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.private_subnet_cidr[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-private-subnet-${local.azs[count.index]}"
    },
    var.eks_vpc_private_subnet_tags
  )
  depends_on = [aws_vpc.vpc]
}

# ----------------------------------------------
# create database subnets
# ----------------------------------------------

resource "aws_subnet" "database" {
  count = var.database_subnet_cidr != null ? length(var.database_subnet_cidr) : 0
  
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.database_subnet_cidr[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-database-subnet-${local.azs[count.index]}"
    }
  )
  depends_on = [aws_vpc.vpc]
}

# ---------------------------------------------------
# create TGW (Transit Gateway) attachment subnets
# ---------------------------------------------------

resource "aws_subnet" "tgw" {
  count = var.tgw_subnet_cidr != null ? length(var.tgw_subnet_cidr) : 0
  
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.tgw_subnet_cidr[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-tgw-subnet-${local.azs[count.index]}"
    }
  )
  depends_on = [aws_vpc.vpc]
}

# ----------------------------------------------------------
# create public route table, routes and subnets association
# ----------------------------------------------------------

# Create public route table
resource "aws_route_table" "public" {
  count = var.public_subnet_cidr != null ? 1 : 0
  vpc_id = aws_vpc.vpc.id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-public-RT"
    }
  )
  depends_on = [aws_subnet.public]
}

# add public route seperately
resource "aws_route" "public" {
  count = var.public_subnet_cidr != null ? 1 : 0

  route_table_id         = aws_route_table.public[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.internet_gateway.id

  depends_on = [aws_route_table.public]
}

# public route table association with public subnets
resource "aws_route_table_association" "public" {
  count = var.public_subnet_cidr != null ? length(var.public_subnet_cidr) : 0
  
  subnet_id      = aws_subnet.public[count.index].id                      
  route_table_id = aws_route_table.public[0].id
  
   lifecycle {
    create_before_destroy = true  # Ensures new association is created before destroying the old one
  }
}

# -----------------------------------------------------------
# create private route table, routes and subnets association 
# -----------------------------------------------------------

# Create private route table
resource "aws_route_table" "private" {
  count = var.private_subnet_cidr != null ? 1 : 0

  vpc_id = aws_vpc.vpc.id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-private-RT"
    }
  )
  depends_on = [aws_subnet.private]
}

# private route table association with private subnets
resource "aws_route_table_association" "private" {
  count = var.private_subnet_cidr != null ? length(var.private_subnet_cidr) : 0

  subnet_id      = aws_subnet.private[count.index].id   
  route_table_id = aws_route_table.private[0].id
}

# ----------------------------------------------
# create database route table 
# ----------------------------------------------

# Create database route table
resource "aws_route_table" "database" {
  count = var.database_subnet_cidr != null ? 1 : 0

  vpc_id = aws_vpc.vpc.id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-database-RT"
    }
  )
  depends_on = [aws_subnet.database]
}

# database route table association with database subnets
resource "aws_route_table_association" "database" {
  count = var.database_subnet_cidr != null ? length(var.database_subnet_cidr) : 0

  subnet_id      = aws_subnet.database[count.index].id    
  route_table_id = aws_route_table.database[0].id
}

# ----------------------------------------------
# create TGW (Transit Gateway) route table 
# ----------------------------------------------

# Create transit gateway route table
resource "aws_route_table" "tgw" {
  count = var.tgw_subnet_cidr != null ? 1 : 0
  vpc_id = aws_vpc.vpc.id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-${local.vpc_name}-tgw-RT"
    }
  )
  depends_on = [aws_subnet.tgw]
}

