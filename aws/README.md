# AWS EKS Terraform 配置

使用 Terraform 在 AWS 上部署一个 EKS 集群。

## 资源清单

- VPC (10.0.0.0/16) + 公有子网 × 2 + 私有子网 × 2
- Internet Gateway + NAT Gateway（AZ-a）
- EKS Cluster（K8s 默认 1.29）
- EKS NodeGroup（默认 3 台 `t3.medium`，可扩到 5）
- IAM Roles（cluster + node）

## 快速开始

```bash
cd aws/
cp terraform.tfvars.example terraform.tfvars
# 编辑 terraform.tfvars，填入你的 AWS access_key / secret_key

terraform init
terraform plan
terraform apply
terraform output kubectl_config_command
# 复制输出的命令，在本机执行以配置 kubectl
```

## 先决条件

- AWS 账号已开通，且你有一个有足够权限的 IAM User（能创建 VPC、EKS、IAM、EC2）
- 本机已安装 AWS CLI：`aws --version`
- 本机已安装 terraform >= 1.5：`terraform --version`
- 本机已配置 kubectl：`kubectl version --client`

## 默认配置

| 项 | 默认 |
|---|---|
| region | ap-northeast-1 |
| K8s 版本 | 1.29 |
| 节点数 | 3（min=3, max=5） |
| 实例类型 | t3.medium |
| VPC CIDR | 10.0.0.0/16 |

调整方式：编辑 `terraform.tfvars`，例如：

```hcl
region             = "cn-north-1"
kubernetes_version = "1.30"
node_count         = 5
node_instance_type = "t3.large"
```

> ⚠️ 修改 `kubernetes_version` 前，请确认 EKS 当前支持该版本（[AWS EKS Kubernetes versions](https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html)）。1.29 自 2024-01 进入标准支持，标准支持期 14 个月。

## 销毁

```bash
terraform destroy
```

EKS 集群、VPC、IAM 角色等所有资源会一并清理。**测试完务必销毁以免持续扣费**。

## 常见问题

### `Error: unable to get kubernetes version`
升级 terraform 或 provider：`terraform init -upgrade`。

### NodeGroup 一直 Creating
检查 VPC 子网的路由表，确保 NAT Gateway 状态 available。
