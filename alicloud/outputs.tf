output "cluster_id" {
  description = "ACK cluster id"
  value       = alicloud_cs_managed_kubernetes.main.id
}

output "cluster_name" {
  description = "ACK cluster name"
  value       = alicloud_cs_managed_kubernetes.main.name
}

output "kube_config" {
  description = "ACK cluster kubeconfig (YAML)。建议通过 `terraform output -raw kube_config > ~/.kube/config` 写入本地。"
  value       = alicloud_cs_managed_kubernetes.main.kube_config
  sensitive   = true
}

output "kubeconfig_path" {
  description = "使用方式: terraform output -raw kube_config > ~/.kube/config"
  value       = "(echo '用此 output 的 kube_config 内容重定向到 ~/.kube/config')"
}

output "vpc_id" {
  description = "VPC id"
  value       = alicloud_vpc.main.id
}
