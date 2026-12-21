# ----------------------------------------------
# Create private ALB subnets
# ----------------------------------------------

resource "aws_subnet" "alb" {
  # count = var.private_subnet_cidr != null ? length(var.private_subnet_cidr) : 0
  count = var.alb_subnet_count

  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.alb_subnet_cidr[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.common_tags,
    {
      Name = "${local.resource_name}-alb-subnet-${local.azs[count.index]}"
    }
  )
}

# --------------------------------------------------
# Private ALB route table and subnets association
# --------------------------------------------------

# resource "aws_route_table" "alb" {
#   count = length(aws_subnet.alb) > 0 ? 1 : 0

#   vpc_id = aws_vpc.vpc.id

#   tags = merge(
#     var.common_tags,
#     {
#       Name = "${local.resource_name}-alb-RT"
#     }
#   )
# }

resource "aws_route_table_association" "private_alb" {
  count = length(aws_subnet.alb)

  subnet_id      = aws_subnet.alb[count.index].id
  route_table_id = aws_route_table.alb[0].id
}
