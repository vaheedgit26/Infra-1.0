# -----------------------------------------------------------
# Public / Egress VPC attachment 
# -----------------------------------------------------------
resource "aws_ec2_transit_gateway_vpc_attachment" "public" {
  transit_gateway_id = aws_ec2_transit_gateway.roboshop.id
  vpc_id = module.public_vpc.vpc_id
  subnet_ids = module.public_vpc_tgw_subnets.tgw_subnet_ids
  
  dns_support = "enable"
  ipv6_support = "disable"

  tags = merge(
    local.common_tags,
    {
      Name = "roboshop-dev-egress-tgw-attachment"
    }
  )
}

# -----------------------------------------------------------
# EKS Private VPC attachment
# -----------------------------------------------------------
resource "aws_ec2_transit_gateway_vpc_attachment" "eks" {
  transit_gateway_id = aws_ec2_transit_gateway.roboshop.id
  vpc_id = module.eks_private_vpc.vpc_id
  subnet_ids = module.eks_private_vpc_tgw_subnets.tgw_subnet_ids
  
  dns_support = "enable"
  ipv6_support = "disable"

  tags = merge(
    local.common_tags,
    {
      Name = "roboshop-dev-eks-tgw-attachment"
    }
  )
}

# --------------------------------------------------------------
# Database VPC attachment
# --------------------------------------------------------------
resource "aws_ec2_transit_gateway_vpc_attachment" "database" {
  transit_gateway_id = aws_ec2_transit_gateway.roboshop.id
  vpc_id = module.database_vpc.vpc_id
  subnet_ids = module.database_vpc_tgw_subnets.tgw_subnet_ids

  dns_support = "enable"
  ipv6_support = "disable"

  tags = merge(
    local.common_tags,
    {
      Name = "roboshop-dev-database-tgw-attachment"
    }
  )
}
