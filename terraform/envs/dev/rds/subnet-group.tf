resource "aws_db_subnet_group" "rds" {
  name        = "employee-management-dev-db-subnet-group"
  description = "Private database subnets across two Availability Zones"

  subnet_ids = local.private_db_subnet_ids

  tags = {
    Name = "employee-management-dev-db-subnet-group"
  }
}
