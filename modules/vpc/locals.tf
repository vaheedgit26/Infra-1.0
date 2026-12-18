locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.azs_count)
  resource_name = "${var.project}-${var.env}"
  vpc_name = "${var.vpc_name} | default (${local.resource_name}-vpc)"
}
