variable "s3_bucket_name" {}
variable "purpose" { default = "terraform-backend" }
variable "project" {}
variable "env" {}
variable "region" {}

variable "common_tags" { 
  type    = map(string)
  default = {} 
}
