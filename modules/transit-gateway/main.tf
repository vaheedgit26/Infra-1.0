# --------------------------------------------------
# Create TGW attachment subnets
# --------------------------------------------------

resource "aws_subnet" "tgw" {
  count = var.tgw_subnet_count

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
# TGW attachment subnet VPC route table
# --------------------------------------------------

resource "aws_route_table" "tgw" {
  count = var.tgw_subnet_count > 0 ? 1 : 0

  vpc_id = var.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-${var.vpc_name}-tgw-rt"
    }
  )
}


# --------------------------------------------------
# Associate TGW subnets with VPC route table
# --------------------------------------------------

resource "aws_route_table_association" "tgw" {
  count = length(aws_subnet.tgw)

  subnet_id      = aws_subnet.tgw[count.index].id
  route_table_id = aws_route_table.tgw[0].id
}
