# ==================================================
# PUBLIC / EGRESS VPC ROUTES
# ==================================================

resource "aws_route" "public_to_database_tgw" {
  route_table_id         = module.public_vpc.public_route_table_id
  destination_cidr_block = "10.30.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.roboshop.id
}

# ==================================================
# EKS PRIVATE VPC ROUTES
# ==================================================

resource "aws_route" "eks_private_to_tgw" {
  route_table_id         = module.eks_private_vpc.private_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = aws_ec2_transit_gateway.roboshop.id
}

# ==================================================
# DATABASE VPC ROUTES
# ==================================================

resource "aws_route" "database_to_public_tgw" {
  route_table_id         = module.database_vpc.database_route_table_id
  destination_cidr_block = "10.10.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.roboshop.id
}

resource "aws_route" "database_to_eks_tgw" {
  route_table_id         = module.database_vpc.database_route_table_id
  destination_cidr_block = "10.20.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.roboshop.id
}
