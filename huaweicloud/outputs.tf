output "cluster_id" {
  description = "CCE cluster id"
  value       = huaweicloud_cce_cluster.main.id
}

output "cluster_name" {
  description = "CCE cluster name"
  value       = huaweicloud_cce_cluster.main.name
}

output "cluster_status" {
  description = "CCE cluster status"
  value       = huaweicloud_cce_cluster.main.status
}

output "kubectl_config_command" {
  description = "通过 HuaweiCloud CLI 拉取 kubeconfig。详见 README。"
  value       = "hcloud CCE GetClusterUserKubeconfig --ClusterId=${huaweicloud_cce_cluster.main.id} --Region=${var.region} > ~/.kube/config"
}

output "vpc_id" {
  description = "VPC id"
  value       = huaweicloud_vpc.main.id
}