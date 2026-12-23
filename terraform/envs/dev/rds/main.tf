resource "aws_db_instance" "employee_db" {
  identifier = "employee-management-dev-db"

  engine         = "postgres"
  engine_version = "17.12"
  instance_class = "db.t4g.medium"

  allocated_storage     = 50
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = aws_kms_key.rds.arn

  db_name  = "employee_management"
  username = "dbadmin"

  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.rds.arn

  multi_az               = true
  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  backup_retention_period = 35
  backup_window           = "16:00-17:00"
  maintenance_window      = "sun:17:00-sun:18:00"

  auto_minor_version_upgrade = true
  deletion_protection        = true
  skip_final_snapshot        = false
  copy_tags_to_snapshot      = true

  tags = {
    Name = "employee-management-dev-db"
  }
}
