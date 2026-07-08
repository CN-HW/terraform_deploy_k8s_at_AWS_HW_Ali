variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"

  validation {
    condition     = contains(["ap-northeast-1", "cn-north-1", "us-east-1"], var.region)
    error_message = "region must be one of: ap-northeast-1, cn-north-1, us-east-1."
  }
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "eks-multi-cloud-demo"
}

variable "kubernetes_version" {
  description = "Kubernetes version. Apply 前请确认 EKS 当前支持此版本。"
  type        = string
  default     = "1.29"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_count" {
  description = "Desired node count"
  type        = number
  default     = 3

  validation {
    condition     = var.node_count >= 3 && var.node_count <= 5
    error_message = "node_count 必须在 [3, 5] 之间。"
  }
}

variable "node_instance_type" {
  description = "EC2 instance type for nodes"
  type        = string
  default     = "t3.medium"
}

variable "aws_access_key" {
  description = "AWS access key"
  type        = string
  sensitive   = true
}

variable "aws_secret_key" {
  description = "AWS secret key"
  type        = string
  sensitive   = true
}