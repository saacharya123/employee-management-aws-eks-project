data "terraform_remote_state" "rds" {
  backend = "local"

  config = {
    path = "${path.module}/../rds/terraform.tfstate"
  }
}

locals {
  rds_secret_arn  = data.terraform_remote_state.rds.outputs.rds_secret_arn
  rds_kms_key_arn = data.terraform_remote_state.rds.outputs.rds_kms_key_arn
}
