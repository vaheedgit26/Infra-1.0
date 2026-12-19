variable "project" {}
varibale "env" {}
variable "vpc_id" {}
variable "vpc_name" {}

variable "primary_network_interface_id" { default = null }
variable "nat_gateway_id"               { default = null }

variable "availability_zones" { 
  type = list(string)
  default = null
}

variable "tgw_subnet_cidr" { 
  type = list(string) 
  default = null
}

variable "common_tags" {
  type = map
  default = {} 
}
