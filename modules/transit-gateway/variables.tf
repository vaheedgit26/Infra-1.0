variable "project" {
  type = string
}

variable "env" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "availability_zones" {
  type    = list(string)
  default = []

  validation {
    condition     = length(var.availability_zones) >= var.tgw_subnet_count
    error_message = "availability_zones must contain at least tgw_subnet_count AZs."
  }
}

variable "tgw_subnet_count" {
  type    = number
  default = 0

  validation {
    condition     = var.tgw_subnet_count >= 0
    error_message = "tgw_subnet_count cannot be negative."
  }
}

variable "tgw_subnet_cidr" {
  type    = list(string)
  default = []

  validation {
    condition     = length(var.tgw_subnet_cidr) == var.tgw_subnet_count
    error_message = "tgw_subnet_cidr length must equal tgw_subnet_count."
  }
}

variable "common_tags" {
  type    = map(string)
  default = {}
}
