resource "aws_eks_cluster" "main" {
  name     = "employee-management-dev-eks"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = "1.37"

  vpc_config {
    subnet_ids = var.private_subnet_ids

    endpoint_private_access = true
    endpoint_public_access  = true
    public_access_cidrs     = ["101.0.63.93/32"]
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]

  tags = {
    Name = "employee-management-dev-eks"
  }
}
