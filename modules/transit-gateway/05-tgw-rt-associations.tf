# ----------------------------------------------------------------------
# Associate Public VPC attachment with Public TGW Route Table
# ----------------------------------------------------------------------
resource "aws_ec2_transit_gateway_route_table_association" "public" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.public.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.public.id
}

# ----------------------------------------------------------------------
# Associate EKS VPC attachment with EKS TGW Route Table
# ----------------------------------------------------------------------
resource "aws_ec2_transit_gateway_route_table_association" "eks" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.eks.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.eks.id
}

# ----------------------------------------------------------------------
# Associate Database VPC attachment with Database TGW Route Table
# ----------------------------------------------------------------------
resource "aws_ec2_transit_gateway_route_table_association" "database" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.database.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.database.id
}
