# Route internet traffic arriving through TGW to the NAT instance (This is the main step).

resource "aws_route" "tgw_to_nat_route" {
  count = var.tgw_route_table_id != null ? 1 : 0
  
  route_table_id         =  var.tgw_route_table_id                        # module.vpc.private_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   =  module.ec2.primary_network_interface_id       # aws_instance.nat_instance.primary_network_interface_id
}
