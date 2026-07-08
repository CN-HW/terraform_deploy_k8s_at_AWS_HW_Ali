# 阿里云 ACK Terraform 配置

使用 Terraform 在阿里云上部署一个 ACK（Alibaba Cloud Container Service for Kubernetes）Pro 集群。

## 资源清单

- VPC (172.16.0.0/16) + vSwitch × 2（多可用区）
- NAT Gateway + EIP
- ACK Pro 集群（K8s 1.29，3 master，多可用区）
- NodePool（默认 3 台 `ecs.c6.large`，可扩到 5）
- Key Pair（SSH 登录）

## 快速开始

```bash
cd alicloud/
cp terraform.tfvars.example terraform.tfvars
# 编辑 terraform.tfvars，填入你的 ali_access_key / ali_secret_key

terraform init
terraform plan
terraform apply
terraform output -raw kube_config > ~/.kube/config
kubectl get nodes
```

> ACK 的 `alicloud_cs_managed_kubernetes` 资源自带 `kube_config` 输出属性，apply 后直接重定向到本地 kubeconfig，**无需 aliyun CLI**。

## 默认配置

| 项 | 默认 |
|---|---|
| region | cn-hangzhou |
| K8s 版本 | 1.29.1-aliyun.1 |
| 控制面规格 | ack.pro.small |
| 节点数 | 3（min=3, max=5） |
| 实例类型 | ecs.c6.large |
| VPC CIDR | 172.16.0.0/16 |
| vSwitch | 2 个多 AZ |

> ⚠️ `ack.pro.small` 命名以阿里云官方文档为准。`cluster_spec` 是控制面规格，与 worker 的 `node_instance_type` 是两个不同字段。

## 销毁

```bash
terraform destroy
```

## 常见问题

### `Error: vswitch not enough`
你选的 region 可用区不足。修改 `vswitch_cidrs` 与 `instance_types` 以匹配实际可用区。

### `Error: cluster_spec not found`
修改 `cluster_spec` 到当前 region 支持的规格，或改 region。
