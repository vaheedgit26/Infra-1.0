output "tgw_subnet_ids" {
  description = "Transit Gateway attachment subnet IDs"
  value       = aws_subnet.tgw[*].id
}

output "tgw_attachment_route_table_id" {
  description = "VPC route table associated with TGW attachment subnets"
  value       = try(aws_route_table.tgw[0].id, null)
}
