# 华为云 CCE Terraform 配置

使用 Terraform 在华为云上部署一个 CCE（云容器引擎）集群。

## 资源清单

- VPC (192.168.0.0/16) + 子网（CCE 容器网段）
- CCE Cluster v3 (Turbo, HA 3 master)
- CCE NodePool（默认 3 台 `s6.medium.2`，可扩到 5）
- SSH Key Pair

## 快速开始

```bash
cd huaweicloud/
cp terraform.tfvars.example terraform.tfvars
# 编辑 terraform.tfvars，填入你的 hw_access_key / hw_secret_key

terraform init
terraform plan
terraform apply
```

## 获取 kubeconfig

CCE 的 kubeconfig 通过 HuaweiCloud CLI 获取。先安装 hcloud：

- Windows: 从 [华为云开发者中心 - 华为云 CLI](https://support.huaweicloud.com/devg-sdk_cli/sdk_cli_00001.html) 下载
- macOS: `brew install huaweicloud-cli`
- Linux: 见官方文档

配置好 AK/SK 后执行（先在本机 `hcloud configure init` 录入凭据）：

```bash
hcloud CCE GetClusterUserKubeconfig \
  --ClusterId=<cluster_id_from_output> \
  --Region=cn-north-4 > ~/.kube/config
kubectl get nodes
```

> ⚠️ 上述 CLI 命令以华为云官方文档为准，本仓库输出只做命令模板生成。

## 默认配置

| 项 | 默认 |
|---|---|
| region | cn-north-4（北京四） |
| K8s 版本 | v1.29 |
| 控制面规格 | cce.s1.small |
| 容器网络 | overlay_l2 |
| 节点数 | 3（min=3, max=5） |
| 节点规格 | s6.medium.2 |
| VPC CIDR | 192.168.0.0/16 |

> ⚠️ `cce.s1.small` 是控制面规格，**与节点池的 ECS 规格 `s6.medium.2` 是两个不同字段**。命名以华为云控制台为准。

## 销毁

```bash
terraform destroy
```

## 常见问题

### `Error: flavor_id not found`
登录华为云 CCE 控制台，创建集群时查看当前 region 下可选的 flavor_id，更新 `terraform.tfvars`。

### NodePool 一直 Creating
CCE 创建 NodePool 涉及 ECS 创建，约 5-10 分钟。等待即可。
