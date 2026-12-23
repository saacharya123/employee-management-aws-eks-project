resource "aws_kms_key" "rds" {
  description             = "Employee Management Dev RDS encryption key"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = {
    Name = "employee-management-dev-rds-kms"
  }
}

resource "aws_kms_alias" "rds" {
  name          = "alias/employee-management-dev-rds"
  target_key_id = aws_kms_key.rds.key_id
}
