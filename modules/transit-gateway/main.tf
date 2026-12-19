# ----------------------------------------------
# Create TGW attachment subnets
# ----------------------------------------------

resource "aws_subnet" "tgw" {
  count = length(var.tgw_subnet_cidr) > 0 ? length(var.tgw_subnet_cidr) : 0
  
  vpc_id                  = var.vpc_id
  cidr_block              = var.tgw_subnet_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-tgw-subnet-${local.azs[count.index]}"
    }
  )
}

# ----------------------------------------------------------
# Create tgw route table, routes and subnets association
# ----------------------------------------------------------

# Create tgw route table
resource "aws_route_table" "tgw" {
  count = length(var.tgw_subnet_cidr) > 0 ? 1 : 0
  vpc_id = var.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-${var.vpc_name}-tgw-RT"
    }
  )
  depends_on = [aws_subnet.tgw]
}

# add public route 
resource "aws_route" "tgw" {
  count = var.tgw_subnet_cidr != null ? 1 : 0

  route_table_id         = aws_route_table.tgw[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.internet_gateway_id

  depends_on = [aws_route_table.public]
}

# TGW route table association with TGW subnets
resource "aws_route_table_association" "tgw" {
  count = var.tgw_subnet_cidr != null ? length(var.tgw_subnet_cidr) : 0
  
  subnet_id      = aws_subnet.tgw[count.index].id                      
  route_table_id = aws_route_table.tgw[0].id
  
   lifecycle {
    create_before_destroy = true            
  }
}

# ----------------------------------------------------------------------------------------
# Route internet traffic arriving through TGW to the NAT instance (This is the main step)
# ----------------------------------------------------------------------------------------

resource "aws_route" "tgw_to_nat_route" {
  route_table_id         =  aws_route_table.tgw[0].id                        
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   =  var.primary_network_interface_id       
}

# ---------------------------------------------------------------------
# resource "aws_route" "tgw_to_nat" {
#   route_table_id         = aws_route_table.tgw.id
#   destination_cidr_block = "0.0.0.0/0"
#   nat_gateway_id         = aws_nat_gateway.main.id
# }
# ---------------------------------------------------------------------
