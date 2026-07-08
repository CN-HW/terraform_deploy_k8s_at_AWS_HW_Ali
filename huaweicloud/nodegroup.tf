resource "huaweicloud_compute_keypair" "main" {
  name       = "${var.cluster_name}-key"
  public_key = var.ssh_public_key
}

resource "huaweicloud_cce_node_pool" "main" {
  cluster_id         = huaweicloud_cce_cluster.main.id
  name               = "${var.cluster_name}-pool"
  flavor_id          = var.node_flavor_id
  node_count         = var.node_count
  availability_zone  = try(data.huaweicloud_availability_zones.available.names[0], null)
  os                 = "EulerOS 2.9"
  initial_node_count = var.node_count

  root_volume {
    size        = 40
    volume_type = "SSD"
  }

  data_volumes {
    size        = 100
    volume_type = "SSD"
  }

  lifecycle {
    create_before_destroy = true
  }
}

data "huaweicloud_availability_zones" "available" {
  region = var.region
}