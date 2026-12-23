resource "aws_db_proxy" "employee_proxy" {
  name                   = "employee-management-dev-proxy"
  engine_family          = "POSTGRESQL"
  role_arn               = aws_iam_role.rds_proxy.arn
  vpc_subnet_ids         = local.private_app_subnet_ids
  vpc_security_group_ids = [aws_security_group.proxy.id]

  require_tls         = true
  idle_client_timeout = 1800
  debug_logging       = false

  auth {
    auth_scheme = "SECRETS"
    secret_arn  = aws_db_instance.employee_db.master_user_secret[0].secret_arn
    iam_auth    = "DISABLED"
  }

  tags = {
    Name = "employee-management-dev-proxy"
  }
}

resource "aws_db_proxy_default_target_group" "employee_proxy" {
  db_proxy_name = aws_db_proxy.employee_proxy.name

  connection_pool_config {
    max_connections_percent      = 90
    max_idle_connections_percent = 50
    connection_borrow_timeout    = 120
  }
}

resource "aws_db_proxy_target" "employee_db" {
  db_proxy_name          = aws_db_proxy.employee_proxy.name
  target_group_name      = aws_db_proxy_default_target_group.employee_proxy.name
  db_instance_identifier = aws_db_instance.employee_db.identifier
}
