variable "vpc_id" {
  description = "VPC ID for EKS"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private application subnet IDs for EKS"
  type        = list(string)
}
