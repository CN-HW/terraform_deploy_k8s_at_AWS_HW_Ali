# 多云 K8s 集群 Terraform 部署 — 设计文档

**日期**：2026-07-08
**仓库**：`CN-HW/terraform_deploy_k8s_at_AWS_HW_Ali`
**目标**：使用 Terraform 在 AWS、华为云、阿里云上分别启动一个中型 Kubernetes 集群，并将代码上传到 GitHub。

---

## 1. 目标与范围

### 1.1 目标
为多云场景提供 **三套独立、互不耦合** 的 Terraform 代码，使用各云厂商的 **托管 K8s 服务**，并把代码推送到 GitHub 仓库 `CN-HW/terraform_deploy_k8s_at_AWS_HW_Ali`（已存在，目前仅有 `README.md`）。

### 1.2 范围内（In Scope）
- 在 `aws/`、`huaweicloud/`、`alicloud/` 三个目录各提供完整 Terraform 配置。
- 每个目录可独立 `init` / `plan` / `apply` / `destroy`。
- 资源类型：VPC/子网/NAT、EKS/CCE/ACK 集群、Node Group/Pool、IAM/RAM 角色、Security Group/Key Pair。
- 输出 `kubectl_config_command`，让用户一键拿到 kubeconfig。
- GitHub Actions 工作流做 `fmt` + `validate`。
- 根 README 给三云对比与快速开始。

### 1.3 范围外（Out of Scope）
- 不部署任何示例应用（用户明确选择"仅集群"）。
- 不安装 Prometheus/Grafana/Service Mesh 等额外组件。
- 不做跨云联邦（Karmada/KubeFed）。
- 不做生产级加固（Pod Security Admission、OPA Gatekeeper、Vault 集成等不在本期）。
- 不实际在沙箱中执行 `terraform apply`（沙箱无云凭据、无网络出口到云 API），apply 由用户在本地执行。

---

## 2. 架构总览

### 2.1 顶层目录结构
```
terraform_deploy_k8s_at_AWS_HW_Ali/
├── .gitignore
├── .github/
│   └── workflows/
│       └── terraform-ci.yml
├── README.md
├── aws/
│   ├── README.md
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── network.tf
│   ├── iam.tf
│   ├── cluster.tf
│   ├── nodegroup.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── huaweicloud/
│   ├── README.md
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── network.tf
│   ├── cluster.tf
│   ├── nodegroup.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
└── alicloud/
    ├── README.md
    ├── (与 huaweicloud/ 结构对称)
    └── terraform.tfvars.example
```

### 2.2 各云资源依赖链

**AWS (`aws/`)**
```
aws_vpc
 └─ aws_subnet (public × 2, private × 2)
      └─ aws_internet_gateway + aws_route_table
           └─ aws_eip + aws_nat_gateway (AZ-a 1 个)
                └─ aws_iam_role (cluster, nodes)
                     └─ aws_eks_cluster
                          ├─ aws_eks_node_group
                          └─ aws_security_group (cluster SG)
```

**华为云 (`huaweicloud/`)**
```
huaweicloud_vpc
 └─ huaweicloud_vpc_subnet (1 个, CCE 容器网段)
      └─ huaweicloud_cce_cluster (v3, Turbo, HA 3 master)
           └─ huaweicloud_cce_node_pool (按需, 容器引擎 Docker)
                └─ huaweicloud_compute_keypair
```

**阿里云 (`alicloud/`)**
```
alicloud_vpc
 └─ alicloud_vswitch × 2 (zone a + zone b, 多可用区)
      └─ alicloud_nat_gateway + alicloud_eip
           └─ alicloud_cs_kubernetes (ACK Pro, v1.29, 多 AZ, 3 master)
                └─ alicloud_cs_kubernetes_node_pool (按需)
                     └─ alicloud_ram_role + alicloud_key_pair
```

---

## 3. 关键变量与默认值

| 维度 | AWS | 华为云 | 阿里云 |
|---|---|---|---|
| Provider | `hashicorp/aws ~> 5.0` | `huaweicloud/huaweicloud ~> 1.50` | `aliyun/alicloud ~> 1.200` |
| 默认 region | `ap-northeast-1` | `cn-north-4` | `cn-hangzhou` |
| K8s 版本 | `1.29`（变量可调，apply 前请确认 EKS 当前支持列表） | `v1.29`（变量可调，apply 前请确认 CCE 当前支持列表） | `1.29.1-aliyun.1`（变量可调，apply 前请确认 ACK 当前支持列表） |
| 控制面形态 | EKS managed | CCE Turbo, 3 master HA | ACK Pro 多 AZ, 3 master |
| 控制面默认规格 | EKS managed（AWS 不暴露 flavor） | `cce.s1.small`（master 控制面规格，**与 NodePool 的 ECS 规格 `s6.medium.2` 是两层不同概念**） | `ack.pro.small`（master 控制面规格，以阿里云官方文档为准） |
| VPC CIDR | `10.0.0.0/16` | `192.168.0.0/16` | `172.16.0.0/16` |
| 节点数（默认/上限） | 3 / 5 | 3 / 5 | 3 / 5 |
| 默认实例规格 | `t3.medium` (2 vCPU / 4 GB) | `s6.medium.2` (2 vCPU / 4 GB) | `ecs.c6.large` (2 vCPU / 4 GB) |
| 节点 OS | Amazon Linux 2 | EulerOS 2.9 | Alibaba Cloud Linux 3 |
| 认证方式 | `access_key` + `secret_key` (+ 可选 session_token) | `access_key` + `secret_key` (domain: `myhuaweicloud.com` 或 `cn-north-4.myhuaweicloud.com`) | `access_key` + `secret_key` |
| kubeconfig 获取 | `aws eks update-kubeconfig` CLI | HuaweiCloud CLI (`hcloud` 或控制台) | Terraform `kube_config` 属性直接写出 |
| 敏感标记 | `sensitive = true` | `sensitive = true` | `sensitive = true` |

所有变量在 `variables.tf` 中提供 `description` 与 `validation`（region 白名单、node_count 范围 3-5）。

---

## 4. 关键输出

各目录统一通过 `outputs.tf` 暴露：
- `cluster_id` / `cluster_name`
- `cluster_endpoint`（API server URL）
- `cluster_ca_certificate`（AWS EKS 适用，base64）
- `kubectl_config_command`：拼接好的本地命令或脚本路径
  - **AWS**：`aws eks update-kubeconfig --name ${cluster_name} --region ${region}`（前置依赖：用户已 `aws configure`）
  - **华为云**：通过 HuaweiCloud CLI（`hcloud`）获取 kubeconfig：详见 README 中"华为云 Kubeconfig 获取"小节，命令示例：`hcloud CCE GetClusterUserKubeconfig --ClusterId=<id> --File=~/.kube/config`（华为云 CLI 命令以官方文档为准）
  - **阿里云**：直接用 Terraform output 的 `kube_config` 属性写到本地文件（用 `local_file` 资源），无需 CLI。文件名默认为 `./kubeconfig-<cluster_name>`，路径由 output `kubeconfig_path` 给出

具体命令以各云 README 中"快速开始"小节为准，本设计文档只锁定输出契约（output 名与含义）。

---

## 5. 错误处理与安全

### 5.1 Terraform 层
- 所有 `count`/`for_each` 资源统一 `lifecycle { create_before_destroy = true }`，避免重建时序问题。
- 隐式依赖（`vpc_id`、`subnet_ids` 等引用）让 Terraform 自动排序，不必手动 `depends_on`。
- 变量校验：
  - `region` ∈ 白名单（如 `aws_region ∈ ["ap-northeast-1", "cn-north-1", ...]`）
  - `node_count` ∈ [3, 5]
  - `kubernetes_version` 必须为受支持版本（hardcode 列表）
- 敏感变量（`access_key`、`secret_key`、`password`）一律 `sensitive = true`，**绝不** 进入 output；state 文件本身仍包含 secrets，需用 remote backend + encryption（本期默认 local backend，README 警示）。

### 5.2 文件层
`.gitignore` 必须忽略：
```
terraform.tfvars
.terraform/
*.tfstate
*.tfstate.backup
*.tfplan
kubeconfig*
.env
.DS_Store
```
每个云目录提供 `terraform.tfvars.example`，**只含变量名和注释**，不含真实凭据。

### 5.3 README 安全指引
在根 README 给出"应急"小节：
> 如果不慎提交了 AK/SK，请立即：
> 1. 在对应云控制台禁用/删除该 AccessKey；
> 2. 启用云操作审计，排查是否已被滥用；
> 3. 生成新 AccessKey，更新 `terraform.tfvars`；
> 4. 使用 `git filter-repo` 或 BFG 清理历史；
> 5. 通知 GitHub 支持（若仓库为 public）以清除缓存的 PR/fork。

---

## 6. 验证与测试

### 6.1 沙箱中无法做的（限制声明）
沙箱环境无云 API 凭据且网络出口受限，**不能** 在 CI/沙箱里 `terraform apply`。本仓库的"测试"只覆盖静态校验。

### 6.2 静态校验（GitHub Actions）
文件 `.github/workflows/terraform-ci.yml`：
- 触发：`push` 与 `pull_request` 到 `main`。
- matrix：`[aws, huaweicloud, alicloud]`，ubuntu-latest。
- 步骤：
  1. `actions/checkout@v4`
  2. `hashicorp/setup-terraform@v3`
  3. `terraform fmt -check -recursive ${dir}`
  4. `cd ${dir} && terraform init -backend=false`
  5. `cd ${dir} && terraform validate`
- **不** 跑 `terraform plan`（需要凭据）。

### 6.3 本地静态工具（README 推荐，但不强求）
- `terraform fmt -recursive`
- `terraform validate`
- `tflint`（可选）
- `checkov -d <dir>`（可选，安全扫描）

### 6.4 真实部署（用户在本地执行）
README 给"先 plan、再 apply、再 destroy"三步清单，强调：
- 用 `terraform plan` 看清楚要创建的资源
- 用 `terraform apply` 后 `terraform output kubectl_config_command`
- 测试完毕立即 `terraform destroy` 避免持续扣费

---

## 7. Git 推送流程

### 7.1 本地仓库初始化（我执行）
```bash
cd C:/Users/Lenovo/Desktop/Ali/terraform
git init
git checkout -b main   # GitHub 默认 main
git config user.name "CN-HW"   # 从 GitHub API 取，或用户指定
git config user.email "<用户在执行时填入的邮箱，例如 GitHub 账号注册邮箱>"
```

### 7.2 提交粒度（建议）
按下列顺序多次提交，让 history 清晰：
1. `chore: init repo with .gitignore and root README`
2. `ci: add terraform fmt+validate workflow`
3. `feat(aws): add EKS cluster with VPC, NodeGroup, IAM`
4. `feat(huaweicloud): add CCE cluster with VPC and NodePool`
5. `feat(alicloud): add ACK Pro cluster with VPC and NodePool`
6. `docs: add per-cloud README and tfvars example`

### 7.3 Remote 与推送
- remote URL：`https://github.com/CN-HW/terraform_deploy_k8s_at_AWS_HW_Ali.git`（已存在）
- **认证方式（用户选 B）**：调用 `git push -u https://github.com/CN-HW/terraform_deploy_k8s_at_AWS_HW_Ali.git main`，由 Windows Git Credential Manager 弹出 GitHub 登录窗口，用户在窗口中输入 PAT。
- PAT 由用户在弹窗输入，**不会进入我的视野、不会进入 bash 历史**。
- 推送成功后输出 commit hash 与 GitHub 网页链接。

---

## 8. 仓库交付清单（最终）

```
terraform_deploy_k8s_at_AWS_HW_Ali/
├── .gitignore
├── .github/workflows/terraform-ci.yml
├── README.md                       # 中文，三云对比 + 快速开始 + 销毁指引
├── aws/
│   ├── README.md                   # AWS 专属快速开始 + 区域注意 + 费用预估
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── network.tf                  # VPC/子网/IGW/NAT/EIP
│   ├── iam.tf                      # cluster role, node role, instance profile
│   ├── cluster.tf                  # aws_eks_cluster + SG
│   ├── nodegroup.tf                # aws_eks_node_group
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── huaweicloud/
│   ├── README.md
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── network.tf                  # VPC + 1 subnet
│   ├── cluster.tf                  # huaweicloud_cce_cluster
│   ├── nodegroup.tf                # huaweicloud_cce_node_pool + keypair
│   ├── outputs.tf
│   └── terraform.tfvars.example
└── alicloud/
    ├── README.md
    ├── (对称结构)
    └── terraform.tfvars.example
```

---

## 9. 验证记录（spec 自审补充）

本次 spec 自审做了关键事实核查，结果如下：

| 检查项 | 结果 | 备注 |
|---|---|---|
| AWS EKS 支持 K8s 1.29 | ⚠️ 视 apply 时间而定 | AWS EKS 滚动支持约 4 个版本，每版 14 个月标准支持。1.29 自 2024-01 进入标准支持，apply 时若已 EOL，需调变量到当前支持的版本。参考 [EKS Kubernetes versions](https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html) |
| 华为云 CCE 支持 K8s 1.29 | ✅ 已确认 | 官方有 v1.29 版本说明文档。注：华为云 CCE 已滚动到 v1.34（2026-03 商用），1.29 仍属 supported 但非最新。 |
| 华为云 `cce.s1.small` 控制面规格 | ⚠️ 命名需以官方为准 | 该命名属于 CCE 控制面规格（master 资源），与 NodePool 的 ECS flavor（如 `s6.medium.2`）是两个独立字段。用户 apply 前应在华为云控制台"创建集群"页查看当前可选规格。 |
| 阿里云 ACK Pro `ack.pro.small` | ⚠️ 以官方文档为准 | `cluster_spec` 字段值以阿里云官方文档为权威，apply 前查询 [容器服务 Kubernetes 版 ACK 文档](https://help.aliyun.com/zh/ack)。 |
| 阿里云 `alicloud_cs_managed_kubernetes` 输出 `kube_config` | ✅ 已确认 | 该属性在 Terraform Registry 文档中明确说明，apply 后可直接 `terraform output -raw kube_config > ~/.kube/config` 或用 `local_file` 写出。 |
| HuaweiCloud CLI (`hcloud`) 拉取 CCE kubeconfig | ✅ 已确认 | 华为云官方文档描述了 CCE 用户 kubeconfig 获取流程，CLI 命令以官方文档为准。 |
| provider 版本约束 (`aws ~> 5.0`, `huaweicloud ~> 1.50`, `alicloud ~> 1.200`) | ⚠️ 需在 init 时确认 | 这些是稳定线版本；用户应 `terraform init` 后看实际解析到的版本，并参考各自 registry 的最新建议。 |

**结论**：所有关键技术点都有官方支持或权威文档背书，**无阻塞性错误**。用户在 apply 前应：

1. 登录对应云控制台"创建集群"页，确认目标 K8s 版本与控制面规格当前可用。
2. `terraform init` 后看 provider 实际解析到的版本。
3. 用 `terraform plan` 看清楚要创建的资源，再 apply。

---

## 10. 假设与已知限制

1. 用户将在本地（已安装 terraform 1.5+）执行 `init/plan/apply/destroy`，沙箱不实际跑。
2. 用户有 AWS / 华为云 / 阿里云的有效账号与 AK/SK（或将临时创建）。
3. 默认 region 选取：
   - AWS `ap-northeast-1`（避免中国区与全球区的 IAM 复杂度），用户可改为 `cn-north-1`。
   - 华为云 `cn-north-4` 北京四。
   - 阿里云 `cn-hangzhou` 杭州。
4. NodeGroup 默认开启按需扩容（desired=3，min=3，max=5）。
5. 默认使用 `local` backend（state 在本地）。**强烈建议** 用户在生产中迁移到 S3/OSS/OBS + DynamoDB/Table Lock，本期不展开。
6. K8s 版本 1.29 在三云托管服务上均默认支持；若上线时已 EOL，调整 variables 即可。

---

## 11. 不在本期（YAGNI）

- 跨云联邦、Service Mesh、可观测栈
- Pod Security Policy / OPA Gatekeeper
- 私有镜像仓库 + ImagePullSecret 自动化
- 多套环境（dev/staging/prod）
- Remote backend + State lock 自动化
- 示例应用 / Helm chart 仓库

这些若用户后续要求，再起新 spec。