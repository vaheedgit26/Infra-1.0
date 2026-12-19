variable "project" {}
varibale "env" {}
variable "vpc_id" {}
variable "vpc_name" {}
variable "tgw_subnet_cidr" {}
variable "internet_gateway_id" {}
variable "primary_network_interface_id" {}

variable "availability_zones" { type = list(string) }
variable "tgw_subnet_cidr"    { type = list(string) }
variable "nat_gateway_id"     { default = null }

variable "common_tags" {
  type = map
  default = {} 
}
