resource "aws_security_group" "proxy" {
  name        = "employee-management-dev-rds-proxy-sg"
  description = "Allow PostgreSQL connections from EKS to RDS Proxy"
  vpc_id      = local.vpc_id

  ingress {
    description     = "PostgreSQL access from EKS"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [local.eks_cluster_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "employee-management-dev-rds-proxy-sg"
  }
}
