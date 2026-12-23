# IAM role assumed by the backend through EKS Pod Identity
resource "aws_iam_role" "backend_pod_identity" {
  name = "employee-management-dev-backend-secrets-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })

  tags = {
    Name = "employee-management-dev-backend-secrets-role"
  }
}

# Allow backend to retrieve only its RDS credentials
resource "aws_iam_role_policy" "backend_secrets_access" {
  name = "employee-management-dev-backend-secrets-access"
  role = aws_iam_role.backend_pod_identity.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadRDSSecret"
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = local.rds_secret_arn
      },
      {
        Sid      = "DecryptRDSSecret"
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = local.rds_kms_key_arn
        Condition = {
          StringEquals = {
            "kms:ViaService"                  = "secretsmanager.ap-southeast-2.amazonaws.com"
            "kms:EncryptionContext:SecretARN" = local.rds_secret_arn
          }
        }
      }
    ]
  })
}

# Associate the IAM role with the backend Kubernetes ServiceAccount
resource "aws_eks_pod_identity_association" "backend" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "default"
  service_account = "backend-sa"
  role_arn        = aws_iam_role.backend_pod_identity.arn
}
