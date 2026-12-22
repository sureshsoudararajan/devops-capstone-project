locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket" "project_storage" {
  bucket = "${var.project_name}-${var.environment}-storage"

  tags = local.common_tags
}