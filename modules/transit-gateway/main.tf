# --------------------------------------------------
# Create TGW attachment subnets
# --------------------------------------------------

resource "aws_subnet" "tgw" {
  count = var.tgw_subnet_count              # length(var.tgw_subnet_cidr)

  vpc_id            = var.vpc_id
  cidr_block        = var.tgw_subnet_cidr[count.index]
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = false

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-tgw-subnet-${var.availability_zones[count.index]}"
    }
  )
}

# --------------------------------------------------
# TGW attachment subnet route table
# --------------------------------------------------

resource "aws_route_table" "tgw" {
  # count = length(var.tgw_subnet_cidr) > 0 ? 1 : 0
  count = length(aws_subnet.tgw) > 0 ? 1 : 0

  vpc_id = var.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-${var.vpc_name}-tgw-rt"
    }
  )
}

# --------------------------------------------------
# Route internet traffic to NAT Instance ENI
# --------------------------------------------------

resource "aws_route" "tgw_to_nat" {
  # count = length(var.tgw_subnet_cidr) > 0 ? 1 : 0
  count = (length(aws_subnet.tgw) > 0 && var.primary_network_interface_id != null) ? 1 : 0

  route_table_id = aws_route_table.tgw[0].id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id = var.primary_network_interface_id
}

# --------------------------------------------------
# Associate TGW subnets with VPC route table
# --------------------------------------------------

resource "aws_route_table_association" "tgw" {
  count = length(aws_subnet.tgw)          # length(var.tgw_subnet_cidr)

  subnet_id = aws_subnet.tgw[count.index].id
  route_table_id = aws_route_table.tgw[0].id
}




# ---------------------------------------------------------------------
# resource "aws_route" "tgw_to_nat" {
#   route_table_id         = aws_route_table.tgw.id
#   destination_cidr_block = "0.0.0.0/0"
#   nat_gateway_id         = aws_nat_gateway.main.id
# }
# ---------------------------------------------------------------------
