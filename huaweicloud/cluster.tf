resource "huaweicloud_cce_cluster" "main" {
  name                   = var.cluster_name
  flavor_id              = var.flavor_id
  vpc_id                 = huaweicloud_vpc.main.id
  subnet_id              = huaweicloud_vpc_subnet.main.id
  container_network_type = var.container_network_type
  container_network_cidr = "172.16.0.0/16"
  service_network_cidr   = "10.247.0.0/16"
  kubernetes_version     = var.kubernetes_version

  lifecycle {
    create_before_destroy = true
  }
}