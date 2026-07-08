provider "aws" {
  region     = var.region
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key

  default_tags {
    tags = {
      ManagedBy   = "terraform"
      Project     = "multi-cloud-k8s"
      Environment = var.environment
    }
  }
}