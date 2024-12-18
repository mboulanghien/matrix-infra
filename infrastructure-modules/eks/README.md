# Module Terraform AWS - EKS

## Description

Ce module Terraform déploie un cluster [Amazon Elastic Kubernetes Service (EKS)](https://aws.amazon.com/fr/eks/) entièrement configuré et sécurisé. Les secrets stockés sur `etcd` sont chiffrés via `encryption_config` (AWS KMS Key).

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_flux"></a> [flux](#provider\_flux) | n/a |
| <a name="provider_gitlab"></a> [gitlab](#provider\_gitlab) | n/a |
| <a name="provider_helm"></a> [helm](#provider\_helm) | n/a |
| <a name="provider_kubernetes"></a> [kubernetes](#provider\_kubernetes) | n/a |
| <a name="provider_tls"></a> [tls](#provider\_tls) | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_eks_addon.pod_identity](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_addon) | resource |
| [aws_eks_cluster.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster) | resource |
| [aws_eks_node_group.eks_node_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_node_group) | resource |
| [aws_eks_pod_identity_association.cert_manager_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_eks_pod_identity_association.efs_csi_driver](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_eks_pod_identity_association.eso_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_eks_pod_identity_association.external_dns_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_eks_pod_identity_association.loki_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_iam_policy.eks_cert_manager_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.eks_external_dns_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.eks_kms_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.loki_storage_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.secrets_read_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy_attachment.eks_kms_policy_attachment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy_attachment) | resource |
| [aws_iam_role.cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.efs_csi_driver](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.eks_cluster_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.eks_node_group_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.eks_role_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.eso](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.loki_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.efs_csi_driver](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_cluster_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_cni_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_ecr_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_node_group_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_vpc_resource_controller_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eso](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.loki_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kms_alias.eks_etcd_alias](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.eks_etcd_encryption](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_s3_bucket.loki_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_security_group.eks_cluster_sg](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_security_group.eks_node_sg](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [flux_bootstrap_git.this](https://registry.terraform.io/providers/hashicorp/flux/latest/docs/resources/bootstrap_git) | resource |
| [gitlab_deploy_key.this](https://registry.terraform.io/providers/hashicorp/gitlab/latest/docs/resources/deploy_key) | resource |
| [helm_release.cert_manager](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.efs_csi_driver](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.external_dns](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.external_secrets_operator](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [kubernetes_namespace.cert_manager](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace) | resource |
| [kubernetes_namespace.external_dns](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace) | resource |
| [kubernetes_namespace.external_secrets](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace) | resource |
| [kubernetes_namespace.matrix](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace) | resource |
| [kubernetes_namespace.monitoring](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace) | resource |
| [kubernetes_service_account.loki_service_account](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/service_account) | resource |
| [kubernetes_storage_class_v1.efs](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/storage_class_v1) | resource |
| [tls_private_key.flux_key](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_eks_cluster.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_cluster) | data source |
| [aws_eks_cluster_auth.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_cluster_auth) | data source |
| [aws_secretsmanager_secret.gitlab_token](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret) | data source |
| [aws_secretsmanager_secret_version.gitlab_token_version](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret_version) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_efs_file_system_id"></a> [aws\_efs\_file\_system\_id](#input\_aws\_efs\_file\_system\_id) | The ID of the main Elastic File System (EFS) to be used in the EKS cluster. | `string` | n/a | yes |
| <a name="input_capacity_type"></a> [capacity\_type](#input\_capacity\_type) | The type of capacity for the EKS Node Group (e.g., 'ON\_DEMAND', 'SPOT'). | `string` | `"ON_DEMAND"` | no |
| <a name="input_cert_manager_namespace"></a> [cert\_manager\_namespace](#input\_cert\_manager\_namespace) | The Kubernetes namespace for Cert Manager. | `string` | `"cert-manager"` | no |
| <a name="input_cert_manager_sa"></a> [cert\_manager\_sa](#input\_cert\_manager\_sa) | The name of the service account for Cert Manager. | `string` | `"cert-manager-sa"` | no |
| <a name="input_create_cert_manager"></a> [create\_cert\_manager](#input\_create\_cert\_manager) | Flag to determine whether to create Cert Manager for managing TLS certificates. | `bool` | `true` | no |
| <a name="input_create_edns"></a> [create\_edns](#input\_create\_edns) | Flag to determine whether to create the External DNS Operator. | `bool` | `true` | no |
| <a name="input_create_efs"></a> [create\_efs](#input\_create\_efs) | Flag to determine whether to create an EFS CSI Driver. | `bool` | `true` | no |
| <a name="input_create_eso"></a> [create\_eso](#input\_create\_eso) | Flag to determine whether to create the External Secrets Operator. | `bool` | `true` | no |
| <a name="input_create_loki_storage"></a> [create\_loki\_storage](#input\_create\_loki\_storage) | Flag to determine whether to create Loki Storage components to store logs on S3 bucket. | `bool` | `true` | no |
| <a name="input_desired_size"></a> [desired\_size](#input\_desired\_size) | The desired number of worker nodes in the private subnet of the EKS cluster. | `number` | `2` | no |
| <a name="input_edns_namespace"></a> [edns\_namespace](#input\_edns\_namespace) | The Kubernetes namespace for the External DNS Operator. | `string` | `"external-dns"` | no |
| <a name="input_edns_sa"></a> [edns\_sa](#input\_edns\_sa) | The name of the service account for the External DNS Operator. | `string` | `"external-dns-sa"` | no |
| <a name="input_efs_csi_driver_namespace"></a> [efs\_csi\_driver\_namespace](#input\_efs\_csi\_driver\_namespace) | The Kubernetes namespace in which the EFS CSI Driver will be deployed. | `string` | `"matrix"` | no |
| <a name="input_efs_csi_driver_sa"></a> [efs\_csi\_driver\_sa](#input\_efs\_csi\_driver\_sa) | The name of the service account for the EFS CSI Driver. | `string` | `"efs-csi-controller-sa"` | no |
| <a name="input_eks_version"></a> [eks\_version](#input\_eks\_version) | The Kubernetes version for the EKS cluster. | `string` | `"1.31"` | no |
| <a name="input_env"></a> [env](#input\_env) | The name of the environment (e.g., 'dev', 'staging', 'prod'). | `string` | n/a | yes |
| <a name="input_eso_namespace"></a> [eso\_namespace](#input\_eso\_namespace) | The Kubernetes namespace for the External Secrets Operator. | `string` | `"external-secrets"` | no |
| <a name="input_eso_sa"></a> [eso\_sa](#input\_eso\_sa) | The name of the service account for the External Secrets Operator. | `string` | `"external-secrets"` | no |
| <a name="input_flux_cluster_path"></a> [flux\_cluster\_path](#input\_flux\_cluster\_path) | The path in the Git repository where Flux will sync cluster configurations. | `string` | n/a | yes |
| <a name="input_flux_dk_gitlab_project"></a> [flux\_dk\_gitlab\_project](#input\_flux\_dk\_gitlab\_project) | The GitLab project in which the deploy key for Flux must be created. | `string` | n/a | yes |
| <a name="input_flux_git_repository_url"></a> [flux\_git\_repository\_url](#input\_flux\_git\_repository\_url) | The Git repository URL that Flux will watch for configuration updates. | `string` | n/a | yes |
| <a name="input_instance_types"></a> [instance\_types](#input\_instance\_types) | A list of instance types to be used for the EKS Node Group. | `list(string)` | <pre>[<br/>  "t3a.large"<br/>]</pre> | no |
| <a name="input_loki_bucket_name"></a> [loki\_bucket\_name](#input\_loki\_bucket\_name) | The name of the S3 bucket where to store Loki chunks. | `string` | `"loki-s3-storage"` | no |
| <a name="input_loki_sa"></a> [loki\_sa](#input\_loki\_sa) | The name of the service account for Loki. | `string` | `"loki-sa"` | no |
| <a name="input_max_size"></a> [max\_size](#input\_max\_size) | The maximum number of worker nodes allowed in the private subnet of the EKS cluster. | `number` | `4` | no |
| <a name="input_min_size"></a> [min\_size](#input\_min\_size) | The minimum number of worker nodes required in the private subnet of the EKS cluster. | `number` | `2` | no |
| <a name="input_monitoring_namespace"></a> [monitoring\_namespace](#input\_monitoring\_namespace) | The Kubernetes namespace for monitoring stack. | `string` | `"monitoring"` | no |
| <a name="input_private_subnets_eks_id"></a> [private\_subnets\_eks\_id](#input\_private\_subnets\_eks\_id) | A list of private subnet IDs to be used for the EKS cluster deployment. | `list(string)` | n/a | yes |
| <a name="input_vpc_cidr_block"></a> [vpc\_cidr\_block](#input\_vpc\_cidr\_block) | The CIDR block associated with the VPC (e.g., '10.0.0.0/16'). | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The ID of the VPC where the resources will be deployed. | `string` | n/a | yes |
| <a name="input_zone_a_mount_target_id"></a> [zone\_a\_mount\_target\_id](#input\_zone\_a\_mount\_target\_id) | The ID of the EFS mount target in Availability Zone A. | `string` | n/a | yes |
| <a name="input_zone_b_mount_target_id"></a> [zone\_b\_mount\_target\_id](#input\_zone\_b\_mount\_target\_id) | The ID of the EFS mount target in Availability Zone B. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->