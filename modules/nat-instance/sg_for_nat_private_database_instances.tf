# Security group for NAT Instance
module "nat_sg" {
    source = "git::https://github.com/vaheedgit26/Infra-1.0.git//modules/sg"
    
    vpc_id         = var.vpc_id
    sg_name        = local.nat-instance-sg
    sg_description = "NAT Instance Security Group"
    common_tags    = var.common_tags
}

# Security group for Private Subnet Instances
module "private_sg" {
    count = length(var.public_subnet_cidr) > 0 ? 1 : 0
    source = "git::https://github.com/vaheedgit26/Infra-1.0.git//modules/sg"
    
    vpc_id         = var.vpc_id
    sg_name        = local.private-instance-sg
    sg_description = "Private Instance Security Group"
    common_tags    = var.common_tags
}

# Security group for Database Subnet Instances
module "database_sg" {
    count = length(var.private_subnet_cidr) > 0 ? 1 : 0
    source = "git::https://github.com/vaheedgit26/Infra-1.0.git//modules/sg"
    
    vpc_id         = var.vpc_id
    sg_name        = local.database-instance-sg
    sg_description = "Database Instance Security Group"
    common_tags    = var.common_tags
}

# NAT Instance Security group rule to allow SSH from remote ip
resource "aws_security_group_rule" "ssh_to_nat" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = [var.remote_ip_to_connect_nat_instance]   #[var.remoteip]
  security_group_id = module.nat_sg.sg_id     # aws_security_group.sg_nat_instance.id
}

# NAT Instance security group rule to allow all traffic from within the VPC
resource "aws_security_group_rule" "vpc-to-nat" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = var.source_cidrs       # [var.vpc_cidr]
  security_group_id = module.nat_sg.sg_id    # aws_security_group.sg_nat_instance.id
}

# Private instances security group rule to allow all traffic from public subnets ( Public Subnets ---> Private Subnets ) 
resource "aws_security_group_rule" "public-subnet-to-private-subnet" {
  # count = length(module.private_sg[0].sg_id) > 0 ? 1 : 0
  count = module.private_sg[0].sg_id != null ? 1 : 0
  
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = var.public_subnet_cidr   # [var.cidr_blocks[3]]
  security_group_id = module.private_sg[0].sg_id    # aws_security_group.sg_test_instance.id
}

# Database Instances security group rule to allow traffic from Private Subnets ( Private Subnets ---> Database Subnets )
resource "aws_security_group_rule" "private-subnet-to-database-subnet" {
  count = length(module.database_sg[0].sg_id) > 0 ? 1 : 0
  
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = var.private_subnet_cidr
  security_group_id = module.database_sg[0].sg_id    # aws_security_group.sg_nat_instance.id
}

# All the outbound rules for each security group will be automatically set when we call security group module ( we have already defined there )
