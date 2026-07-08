variable "region" {
  description = "HuaweiCloud region"
  type        = string
  default     = "cn-north-4"

  validation {
    condition     = contains(["cn-north-4", "cn-east-3", "cn-south-1"], var.region)
    error_message = "region 必须是 cn-north-4 / cn-east-3 / cn-south-1 之一。"
  }
}

variable "cluster_name" {
  description = "CCE cluster name"
  type        = string
  default     = "cce-multi-cloud-demo"
}

variable "kubernetes_version" {
  description = "Kubernetes 版本。Apply 前请确认 CCE 当前支持此版本。"
  type        = string
  default     = "v1.29"
}

variable "flavor_id" {
  description = "CCE 控制面规格（master）。命名以华为云控制台为准，常见如 cce.s1.small。"
  type        = string
  default     = "cce.s1.small"
}

variable "container_network_type" {
  description = "容器网络类型: overlay_l2 / vpc-router / eni"
  type        = string
  default     = "overlay_l2"

  validation {
    condition     = contains(["overlay_l2", "vpc-router", "eni"], var.container_network_type)
    error_message = "container_network_type 必须是 overlay_l2 / vpc-router / eni 之一。"
  }
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "192.168.0.0/16"
}

variable "subnet_cidr" {
  description = "Subnet CIDR（CCE 容器网段）"
  type        = string
  default     = "192.168.0.0/20"
}

variable "node_count" {
  description = "Node pool 节点数"
  type        = number
  default     = 3

  validation {
    condition     = var.node_count >= 3 && var.node_count <= 5
    error_message = "node_count 必须在 [3, 5] 之间。"
  }
}

variable "node_flavor_id" {
  description = "NodePool ECS 规格（如 s6.medium.2）"
  type        = string
  default     = "s6.medium.2"
}

variable "hw_access_key" {
  description = "HuaweiCloud access key"
  type        = string
  sensitive   = true
}

variable "hw_secret_key" {
  description = "HuaweiCloud secret key"
  type        = string
  sensitive   = true
}

variable "ssh_public_key" {
  description = "SSH 公钥（用于登录 Node）。生成方式：ssh-keygen -t ed25519"
  type        = string
  default     = ""
}
