output "tgw_route_table_id" { value = aws_route_table.tgw[0].id }
output "tgw_subnet_ids"       { value = aws_subnet.tgw[*].id  }
