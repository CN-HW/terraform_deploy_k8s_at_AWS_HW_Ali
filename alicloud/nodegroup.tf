resource "alicloud_key_pair" "main" {
  key_pair_name = "${var.cluster_name}-key"
  public_key    = var.ssh_public_key
}

resource "alicloud_cs_kubernetes_node_pool" "main" {
  cluster_id           = alicloud_cs_managed_kubernetes.main.id
  name                 = "${var.cluster_name}-pool"
  vswitch_ids          = alicloud_vswitch.main[*].id
  instance_types       = [var.node_instance_type]
  system_disk_category = "cloud_essd"
  system_disk_size     = 40
  desired_size         = var.node_count
  key_name             = alicloud_key_pair.main.key_pair_name

  lifecycle {
    create_before_destroy = true
  }
}
