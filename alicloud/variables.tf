variable "region" {
  description = "Alibaba Cloud region"
  type        = string
  default     = "cn-hangzhou"

  validation {
    condition     = contains(["cn-hangzhou", "cn-beijing", "cn-shanghai", "cn-shenzhen"], var.region)
    error_message = "region 必须是 cn-hangzhou / cn-beijing / cn-shanghai / cn-shenzhen 之一。"
  }
}

variable "cluster_name" {
  description = "ACK cluster name"
  type        = string
  default     = "ack-multi-cloud-demo"
}

variable "kubernetes_version" {
  description = "ACK Kubernetes 版本。Apply 前请确认 ACK 当前支持此版本。"
  type        = string
  default     = "1.29.1-aliyun.1"
}

variable "cluster_spec" {
  description = "ACK Pro 控制面规格（如 ack.pro.small）。以阿里云官方文档为准。"
  type        = string
  default     = "ack.pro.small"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "172.16.0.0/16"
}

variable "vswitch_cidrs" {
  description = "vSwitch CIDR 列表（多可用区）"
  type        = list(string)
  default     = ["172.16.0.0/20", "172.16.16.0/20"]
}

variable "pod_cidr" {
  description = "Pod CIDR（terway 模式下由 ENI 分配，可不指定）"
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "Service CIDR"
  type        = string
  default     = "172.21.0.0/20"
}

variable "node_count" {
  description = "Worker 节点数"
  type        = number
  default     = 3

  validation {
    condition     = var.node_count >= 3 && var.node_count <= 5
    error_message = "node_count 必须在 [3, 5] 之间。"
  }
}

variable "node_instance_type" {
  description = "Worker 实例规格"
  type        = string
  default     = "ecs.c6.large"
}

variable "ali_access_key" {
  description = "Alibaba Cloud access key"
  type        = string
  sensitive   = true
}

variable "ali_secret_key" {
  description = "Alibaba Cloud secret key"
  type        = string
  sensitive   = true
}

variable "ssh_public_key" {
  description = "SSH 公钥（用于登录 worker）"
  type        = string
  default     = ""
}
