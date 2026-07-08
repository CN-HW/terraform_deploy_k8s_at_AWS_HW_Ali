resource "alicloud_vpc" "main" {
  vpc_name   = "${var.cluster_name}-vpc"
  cidr_block = var.vpc_cidr
}

resource "alicloud_vswitch" "main" {
  count = length(var.vswitch_cidrs)

  vpc_id       = alicloud_vpc.main.id
  cidr_block   = var.vswitch_cidrs[count.index]
  zone_id      = data.alicloud_zones.available.zones[count.index].id
  vswitch_name = "${var.cluster_name}-vsw-${count.index + 1}"
}

data "alicloud_zones" "available" {
  available_resource_creation = "VSwitch"
}

resource "alicloud_nat_gateway" "main" {
  vpc_id               = alicloud_vpc.main.id
  nat_gateway_name     = "${var.cluster_name}-nat"
  vswitch_id           = alicloud_vswitch.main[0].id
  internet_charge_type = "PayByLcu"
}

resource "alicloud_eip" "nat" {
  address_name         = "${var.cluster_name}-nat-eip"
  internet_charge_type = "PayByTraffic"
  bandwidth            = "5"
}

resource "alicloud_eip_association" "nat" {
  allocation_id = alicloud_eip.nat.id
  instance_id   = alicloud_nat_gateway.main.id
}