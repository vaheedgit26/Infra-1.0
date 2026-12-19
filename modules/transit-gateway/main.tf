# ----------------------------------------------
# Create TGW attachment subnets
# ----------------------------------------------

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
    },
    var.eks_vpc_private_subnet_tags
  )
  depends_on = [aws_vpc.vpc]
}

# ----------------------------------------------------------
# create tgw route table, routes and subnets association
# ----------------------------------------------------------

# Create tgw route table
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

# add public route seperately
resource "aws_route" "tgw" {
  count = var.tgw_subnet_cidr != null ? 1 : 0

  route_table_id         = aws_route_table.tgw[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.internet_gateway.id

  depends_on = [aws_route_table.public]
}

# public route table association with public subnets
resource "aws_route_table_association" "tgw" {
  count = var.tgw_subnet_cidr != null ? length(var.tgw_subnet_cidr) : 0
  
  subnet_id      = aws_subnet.tgw[count.index].id                      
  route_table_id = aws_route_table.tgw[0].id
  
   lifecycle {
    create_before_destroy = true  # Ensures new association is created before destroying the old one
  }
}


# Route internet traffic arriving through TGW to the NAT instance (This is the main step).

resource "aws_route" "tgw_to_nat_route" {
  count = var.tgw_route_table_id != null ? 1 : 0
  
  route_table_id         =  var.tgw_route_table_id                        # module.vpc.private_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   =  module.ec2.primary_network_interface_id       # aws_instance.nat_instance.primary_network_interface_id
}
