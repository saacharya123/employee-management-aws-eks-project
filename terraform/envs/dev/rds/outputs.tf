output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = aws_db_instance.employee_db.address
}

output "rds_proxy_endpoint" {
  description = "RDS Proxy endpoint for application connections"
  value       = aws_db_proxy.employee_proxy.endpoint
}

output "rds_secret_arn" {
  description = "Secrets Manager ARN for RDS master credentials"
  value       = aws_db_instance.employee_db.master_user_secret[0].secret_arn
}

output "rds_proxy_security_group_id" {
  description = "RDS Proxy security group ID"
  value       = aws_security_group.proxy.id
}

output "rds_kms_key_arn" {
  description = "Customer-managed KMS key ARN for RDS and its master secret"
  value       = aws_kms_key.rds.arn
}
