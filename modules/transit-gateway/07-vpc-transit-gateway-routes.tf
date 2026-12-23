# How routing works:
# -------------------
# Think of it as two stages:
#  1. VPC route table: Decides whether traffic should leave the VPC through the Transit Gateway.
#  2. TGW route table: Decides which VPC attachment should receive that traffic.

# ==================================================
# PUBLIC / EGRESS VPC ROUTES
# ==================================================
resource "aws_route" "public_to_eks_tgw" {
  route_table_id         = module.public_vpc.public_route_table_id
  destination_cidr_block = "10.20.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}

resource "aws_route" "public_to_database_tgw" {
  route_table_id         = module.public_vpc.public_route_table_id
  destination_cidr_block = "10.30.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}

# ==================================================
# EKS PRIVATE VPC ROUTES
# ==================================================

resource "aws_route" "eks_private_to_tgw" {
  route_table_id         = module.eks_private_vpc.private_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}

# ==================================================
# DATABASE VPC ROUTES
# ==================================================

resource "aws_route" "database_to_public_tgw" {
  route_table_id         = module.database_vpc.database_route_table_id
  destination_cidr_block = "10.10.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}

resource "aws_route" "database_to_eks_tgw" {
  route_table_id         = module.database_vpc.database_route_table_id
  destination_cidr_block = "10.20.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}
