resource "alicloud_cs_managed_kubernetes" "main" {
  name                 = var.cluster_name
  cluster_spec         = var.cluster_spec
  kubernetes_version   = var.kubernetes_version
  vswitch_ids          = alicloud_vswitch.main[*].id
  worker_vswitch_ids   = alicloud_vswitch.main[*].id
  new_nat_gateway      = false
  nat_gateway_id       = alicloud_nat_gateway.main.id
  pod_cidr             = var.pod_cidr
  service_cidr         = var.service_cidr
  slb_internet_enabled = true

  dynamic "addons" {
    for_each = [
      { name = "terway-eniip", config = "" },
      { name = "csi-plugin", config = "" },
      { name = "csi-provisioner", config = "" },
      { name = "logtail-ds", config = "{\"IngressDashboardEnabled\":\"true\"}" },
      { name = "metrics-server", config = "" },
      { name = "ack-node-problem-detector", config = "{\"sls_project_name\":\"\"}" },
    ]
    content {
      name   = addons.value.name
      config = addons.value.config
    }
  }
}
