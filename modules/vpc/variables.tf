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
    error_message = "public_subnet_count must be 0 or equal to azs_count."
  }
}

variable "private_subnet_count" {
  type = number
  default = 0

  validation {
    # condition     = (var.private_subnet_count > 0) && (var.private_subnet_count == var.azs_count) && (var.private_subnet_count <= var.max_azs)

    condition     = (var.private_subnet_count == 0) || ((var.private_subnet_count > 0 ) && (var.private_subnet_count == var.azs_count) && (var.private_subnet_count <= var.max_azs))
    error_message = "private_subnet_count must be 0 or equal to azs_count."
  }
}

variable "database_subnet_count" {
  type = number
  default = 0

  validation {
    # condition     = (var.database_subnet_count > 0) && (var.database_subnet_count == var.azs_count) && (var.database_subnet_count <= var.max_azs)

    condition     = (var.database_subnet_count == 0) || ((var.database_subnet_count > 0 ) && (var.database_subnet_count == var.azs_count) && (var.database_subnet_count <= var.max_azs))
    error_message = "database_subnet_count must be 0 or equal to azs_count."
}

variable "tgw_subnet_count" {
  type = number
  default = 0

  validation {
    condition     = (var.tgw_subnet_count == 0) || ((var.tgw_subnet_count > 0 ) && (var.tgw_subnet_count == var.azs_count) && (var.tgw_subnet_count <= var.max_azs))
    error_message = "tgw_private_subnet_count must be 0 or equal to azs_count."
  }
}

variable "alb_public_subnet_count" {
  type = number
  default = 0

  validation {
    condition     = (var.alb_public_subnet_count == 0) || ((var.alb_public_subnet_count > 0 ) && (var.alb_public_subnet_count == var.azs_count) && (var.alb_public_subnet_count <= var.max_azs))
    error_message = "alb_public_subnet_count must be 0 or equal to azs_count."
  }
}

variable "alb_private_subnet_count" {
  type = number
  default = 0

  validation {
    condition     = (var.alb_private_subnet_count == 0) || ((var.alb_private_subnet_count > 0 ) && (var.alb_private_subnet_count == var.azs_count) && (var.alb_private_subnet_count <= var.max_azs))
    error_message = "alb_private_subnet_count must be 0 or equal to azs_count."
  }
}
# ============================================================================================================================================ #
variable "public_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    # condition     = length(var.public_subnet_cidr) > 0 && length(var.public_subnet_cidr) == var.public_subnet_count && length(var.public_subnet_cidr) <= var.max_azs

    condition     = var.public_subnet_cidr == null || (length(var.public_subnet_cidr) == var.public_subnet_count && length(var.public_subnet_cidr) <= var.max_azs)
    error_message = "public_subnet_cidr must match public_subnet_count"
  }
}

variable "private_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    # condition     = length(var.private_subnet_cidr) > 0 && length(var.private_subnet_cidr) == var.private_subnet_count && length(var.private_subnet_cidr) <= var.max_azs

    condition     = var.private_subnet_cidr == null || (length(var.private_subnet_cidr) == var.private_subnet_count && length(var.private_subnet_cidr) <= var.max_azs)
    error_message = "private_subnet_cidr must match private_subnet_count"
  }
}

variable "database_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    # condition     = length(var.database_subnet_cidr) > 0 && length(var.database_subnet_cidr) == var.database_subnet_count && length(var.database_subnet_cidr) <= var.max_azs

    condition     = var.database_subnet_cidr == null || (length(var.database_subnet_cidr) == var.database_subnet_count && length(var.database_subnet_cidr) <= var.max_azs)
    error_message = "database_subnet_cidr must match database_subnet_count"
  }
}

variable "tgw_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    condition     = var.tgw_subnet_cidr == null || (length(var.tgw_subnet_cidr) > 0 && length(var.tgw_subnet_cidr) == var.tgw_subnet_count && length(var.tgw_subnet_cidr) <= var.max_azs)
    error_message = "tgw_subnet_cidr must match tgw_subnet_count"
  }
}

variable "alb_public_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    condition     = var.alb_public_subnet_cidr == null || (length(var.alb_public_subnet_cidr) > 0 && length(var.alb_public_subnet_cidr) == var.alb_public_subnet_count && length(var.alb_public_subnet_cidr) <= var.max_azs)
    error_message = "alb_public_subnet_cidr must match alb_public_subnet_count"
  }
}

variable "alb_private_subnet_cidr" {
  type = list(string)
  default = null

  validation {
    condition     = var.alb_private_subnet_cidr == null || (length(var.alb_private_subnet_cidr) > 0 && length(var.alb_private_subnet_cidr) == var.alb_private_subnet_count && length(var.alb_private_subnet_cidr) <= var.max_azs)
    error_message = "alb_private_subnet_cidr must match alb_private_subnet_count"
  }
}
