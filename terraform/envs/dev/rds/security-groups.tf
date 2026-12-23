resource "aws_security_group" "rds" {
  name        = "employee-management-dev-rds-sg"
  description = "Allow PostgreSQL access from RDS Proxy only"
  vpc_id      = local.vpc_id

  ingress {
    description     = "PostgreSQL access from RDS Proxy"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.proxy.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "employee-management-dev-rds-sg"
  }
}
