# --------------------------------------------------
# Public VPC TGW Route Table
# --------------------------------------------------
resource "aws_ec2_transit_gateway_route_table" "public" {

  transit_gateway_id = aws_ec2_transit_gateway.roboshop.id

  tags = merge(
    local.common_tags,
    {
      Name = "roboshop-dev-egress-tgw-rt"
    }
  )
}

# --------------------------------------------------
# EKS VPC TGW Route Table
# --------------------------------------------------
resource "aws_ec2_transit_gateway_route_table" "eks" {

  transit_gateway_id = aws_ec2_transit_gateway.roboshop.id

  tags = merge(
    local.common_tags,
    {
      Name = "roboshop-dev-eks-tgw-rt"
    }
  )
}

# --------------------------------------------------
# Database VPC TGW Route Table
# --------------------------------------------------
resource "aws_ec2_transit_gateway_route_table" "database" {

  transit_gateway_id = aws_ec2_transit_gateway.roboshop.id

  tags = merge(
    local.common_tags,
    {
      Name = "roboshop-dev-database-tgw-rt"
    }
  )
}
