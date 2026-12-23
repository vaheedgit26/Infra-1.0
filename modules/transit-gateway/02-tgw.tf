# --------------------------------------------------
# Create Transit Gateway 
# --------------------------------------------------
resource "aws_ec2_transit_gateway" "tgw" {
  description = "RoboShop DEV Transit Gateway"
  amazon_side_asn = 64512
  
  dns_support = "enable"
  vpn_ecmp_support = "enable"

  # Disable automatic association.
  # We will explicitly associate each VPC attachment with its respective TGW route table.
  default_route_table_association = "disable"

  # Disable automatic propagation.
  # We will explicitly configure TGW routes.
  default_route_table_propagation = "disable"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.project}-${var.env}-tgw"
    }
  )
}

output "transit_gateway_id" {
  description = "RoboShop DEV Transit Gateway ID"
  value       = aws_ec2_transit_gateway.tgw.id
}
