data "terraform_remote_state" "networking" {
  backend = "local"

  config = {
    path = "${path.module}/../networking/terraform.tfstate"
  }
}

data "terraform_remote_state" "eks" {
  backend = "local"

  config = {
    path = "${path.module}/../eks/terraform.tfstate"
  }
}

locals {
  vpc_id                        = data.terraform_remote_state.networking.outputs.vpc_id
  private_db_subnet_ids         = data.terraform_remote_state.networking.outputs.private_db_subnet_ids
  private_app_subnet_ids        = data.terraform_remote_state.networking.outputs.private_app_subnet_ids
  eks_cluster_security_group_id = data.terraform_remote_state.eks.outputs.eks_cluster_security_group_id
}

# Private application subnets for RDS Proxy
