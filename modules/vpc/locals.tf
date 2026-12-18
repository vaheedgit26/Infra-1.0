locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.azs_count)
  resource_name = "${var.project}-${var.env}"
  # vpc_name = coalesce(var.vpc_name, "${local.resource_name}-vpc")

  vpc_name = var.vpc_name != null && trimspace(var.vpc_name) != "" ? var.vpc_name : "${local.resource_name}-vpc"   
}
