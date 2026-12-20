variable "vpc_cidr" {}
variable "project" {}
variable "env" {}

variable "vpc_name" {
  description = "Custom VPC name"
  type        = string
  default     = null
}

variable "vpc_count" {
  type = number
  default = 1
}

# Tag related variable
variable "common_tags" {
  type = map
  default = {} 
}

variable "create_nat_gateway" { 
  type = bool 
  default = false
}

variable "create_nat_instance" {
  type = bool
  default = false
}

variable "map_public_ip_on_launch" {
  type = bool
  default = true
}

# EKS related
variable "eks_cluster_name" {
  type = string
  default = null
}

variable "eks_vpc_public_subnet_tags" {
  type = map
  default = {}
}

variable "eks_vpc_private_subnet_tags" {
  type = map
  default = {}
}

####################################################################
#####               Variable Validations                       #####
####################################################################
variable "max_azs" { 
  type = number
  default = 3
}

variable "azs_count" {
  type = number
  # default = 1

  validation {
    condition     = (var.azs_count > 0) && (var.azs_count <= var.max_azs)
    error_message = "Please provide azs_count min:1 max:3"
  }
}

variable "public_subnet_count" {
  type = number
  default = 0

  validation {
    # condition     = (var.public_subnet_count > 0) && (var.public_subnet_count == var.azs_count) && (var.public_subnet_count <= var.max_azs)

    condition     = (var.public_subnet_count == 0) || ((var.public_subnet_count > 0 ) && (var.public_subnet_count == var.azs_count) && (var.public_subnet_count <= var.max_azs))
    error_message = "Please provide public_subnet_count min:1 max:3 and matches the number of availability zones (var.azs_count)."
  }
}

variable "private_subnet_count" {
  type = number
  default = 0

  validation {
    # condition     = (var.private_subnet_count > 0) && (var.private_subnet_count == var.azs_count) && (var.private_subnet_count <= var.max_azs)

    condition     = (var.private_subnet_count == 0) || ((var.private_subnet_count > 0 ) && (var.private_subnet_count == var.azs_count) && (var.private_subnet_count <= var.max_azs))
    error_message = "Please provide private_subnet_count min:1 max:3 and matches the number of availability zones (var.azs_count)."
  }
}

variable "database_subnet_count" {
  type = number
  default = 0

  validation {
    # condition     = (var.database_subnet_count > 0) && (var.database_subnet_count == var.azs_count) && (var.database_subnet_count <= var.max_azs)

    condition     = (var.database_subnet_count == 0) || ((var.database_subnet_count > 0 ) && (var.database_subnet_count == var.azs_count) && (var.database_subnet_count <= var.max_azs))
    error_message = "Please provide database_subnet_count min:1 max:3 and matches the number of availability zones (var.azs_count)."
  }
}

variable "tgw_subnet_count" {
  type = number
  default = 0

  validation {
    condition     = (var.tgw_subnet_count == 0) || ((var.tgw_subnet_count > 0 ) && (var.tgw_subnet_count == var.azs_count) && (var.tgw_subnet_count <= var.max_azs))
    error_message = "Please provide tgw_subnet_count min:1 max:3 and matches the number of availability zones (var.azs_count)."
  }
}

variable "alb_public_subnet_count" {
  type = number
  default = 0

  validation {
    condition     = (var.alb_public_subnet_count == 0) || ((var.alb_public_subnet_count > 0 ) && (var.alb_public_subnet_count == var.azs_count) && (var.alb_public_subnet_count <= var.max_azs))
    error_message = "Please provide alb_public_subnet_count min:1 max:3 and matches the number of availability zones (var.azs_count)."
  }
}

variable "alb_private_subnet_count" {
  type = number
  default = 0

  validation {
    condition     = (var.alb_private_subnet_count == 0) || ((var.alb_private_subnet_count > 0 ) && (var.alb_private_subnet_count == var.azs_count) && (var.alb_private_subnet_count <= var.max_azs))
    error_message = "Please provide alb_private_subnet_count min:1 max:3 and matches the number of availability zones (var.azs_count)."
  }
}
# ============================================================================================================================================ #
variable "public_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    # condition     = length(var.public_subnet_cidr) > 0 && length(var.public_subnet_cidr) == var.public_subnet_count && length(var.public_subnet_cidr) <= var.max_azs

    condition     = var.public_subnet_cidr == null || (length(var.public_subnet_cidr) == var.public_subnet_count && length(var.public_subnet_cidr) <= var.max_azs)
    error_message = "Please provide public_subnet_cidr min:1 max:3 and matches the number of public subnets (var.public_subnet_count)."
  }
}

variable "private_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    # condition     = length(var.private_subnet_cidr) > 0 && length(var.private_subnet_cidr) == var.private_subnet_count && length(var.private_subnet_cidr) <= var.max_azs

    condition     = var.private_subnet_cidr == null || (length(var.private_subnet_cidr) == var.private_subnet_count && length(var.private_subnet_cidr) <= var.max_azs)
    error_message = "Please provide private_subnet_cidr min:1 max:3 and matches the number of private subnets (var.private_subnet_count)."
  }
}

variable "database_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    # condition     = length(var.database_subnet_cidr) > 0 && length(var.database_subnet_cidr) == var.database_subnet_count && length(var.database_subnet_cidr) <= var.max_azs

    condition     = var.database_subnet_cidr == null || (length(var.database_subnet_cidr) == var.database_subnet_count && length(var.database_subnet_cidr) <= var.max_azs)
    error_message = "Please provide database_subnet_cidr min:1 max:3 and matches the number of database subnets (var.database_subnet_count)."
  }
}

variable "tgw_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    condition     = var.tgw_subnet_cidr == null || (length(var.tgw_subnet_cidr) > 0 && length(var.tgw_subnet_cidr) == var.tgw_subnet_count && length(var.tgw_subnet_cidr) <= var.max_azs)
    error_message = "Please provide tgw_subnet_cidr min:1 max:3 and matches the number of TGW subnets (var.tgw_subnet_count)."
  }
}

variable "alb_public_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    condition     = var.alb_public_subnet_cidr == null || (length(var.alb_public_subnet_cidr) > 0 && length(var.alb_public_subnet_cidr) == var.alb_public_subnet_count && length(var.alb_public_subnet_cidr) <= var.max_azs)
    error_message = "Please provide alb_public_subnet_cidr min:1 max:3 and matches the number of alb public subnets (var.alb_private_subnet_count)."
  }
}

variable "alb_private_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    condition     = var.alb_private_subnet_cidr == null || (length(var.alb_private_subnet_cidr) > 0 && length(var.alb_private_subnet_cidr) == var.alb_private_subnet_count && length(var.alb_private_subnet_cidr) <= var.max_azs)
    error_message = "Please provide alb_private_subnet_cidr min:1 max:3 and matches the number of alb private subnets (var.alb_private_subnet_count)."
  }
}
