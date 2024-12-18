variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where the resources will be deployed."
  type        = string
}

variable "eks_version" {
  description = "The Kubernetes version for the EKS cluster."
  default     = "1.31"
  type        = string
}

variable "desired_size" {
  description = "The desired number of worker nodes in the private subnet of the EKS cluster."
  default     = 2
  type        = number
}

variable "max_size" {
  description = "The maximum number of worker nodes allowed in the private subnet of the EKS cluster."
  default     = 4
  type        = number
}

variable "min_size" {
  description = "The minimum number of worker nodes required in the private subnet of the EKS cluster."
  default     = 2
  type        = number
}

variable "capacity_type" {
  description = "The type of capacity for the EKS Node Group (e.g., 'ON_DEMAND', 'SPOT')."
  default     = "ON_DEMAND"
  type        = string
}

variable "instance_types" {
  description = "A list of instance types to be used for the EKS Node Group."
  type        = list(string)
  default     = ["t3a.large"]
}

variable "private_subnets_eks_id" {
  description = "A list of private subnet IDs to be used for the EKS cluster deployment."
  type        = list(string)
}

variable "vpc_cidr_block" {
  description = "The CIDR block associated with the VPC (e.g., '10.0.0.0/16')."
  type        = string
}

# --- Elastic File System --- #
variable "create_efs" {
  description = "Flag to determine whether to create an EFS CSI Driver."
  type        = bool
  default     = true
}

variable "efs_csi_driver_namespace" {
  description = "The Kubernetes namespace in which the EFS CSI Driver will be deployed."
  type        = string
  default     = "matrix"
}

variable "efs_csi_driver_sa" {
  description = "The name of the service account for the EFS CSI Driver."
  type        = string
  default     = "efs-csi-controller-sa"
}

variable "aws_efs_file_system_id" {
  description = "The ID of the main Elastic File System (EFS) to be used in the EKS cluster."
  type        = string
}

variable "zone_a_mount_target_id" {
  description = "The ID of the EFS mount target in Availability Zone A."
  type        = string
}

variable "zone_b_mount_target_id" {
  description = "The ID of the EFS mount target in Availability Zone B."
  type        = string
}

# --- External Secrets Operator --- #
variable "create_eso" {
  description = "Flag to determine whether to create the External Secrets Operator."
  type        = bool
  default     = true
}

variable "eso_namespace" {
  description = "The Kubernetes namespace for the External Secrets Operator."
  type        = string
  default     = "external-secrets"
}

variable "eso_sa" {
  description = "The name of the service account for the External Secrets Operator."
  type        = string
  default     = "external-secrets"
}

# --- External DNS --- #
variable "create_edns" {
  description = "Flag to determine whether to create the External DNS Operator."
  type        = bool
  default     = true
}

variable "edns_namespace" {
  description = "The Kubernetes namespace for the External DNS Operator."
  type        = string
  default     = "external-dns"
}

variable "edns_sa" {
  description = "The name of the service account for the External DNS Operator."
  type        = string
  default     = "external-dns-sa"
}

# --- Cert-manager --- #
variable "create_cert_manager" {
  description = "Flag to determine whether to create Cert Manager for managing TLS certificates."
  type        = bool
  default     = true
}

variable "cert_manager_namespace" {
  description = "The Kubernetes namespace for Cert Manager."
  type        = string
  default     = "cert-manager"
}

variable "cert_manager_sa" {
  description = "The name of the service account for Cert Manager."
  type        = string
  default     = "cert-manager-sa"
}

# --- Flux --- #
variable "flux_git_repository_url" {
  description = "The Git repository URL that Flux will watch for configuration updates."
  type        = string
}

variable "flux_cluster_path" {
  description = "The path in the Git repository where Flux will sync cluster configurations."
  type        = string
}

# --- Gitlab --- #:
variable "flux_dk_gitlab_project" {
  description = "The GitLab project in which the deploy key for Flux must be created."
  sensitive   = true
  type        = string
}

# --- Monitoring --- #
variable "monitoring_namespace" {
  description = "The Kubernetes namespace for monitoring stack."
  type        = string
  default     = "monitoring"
}

variable "create_loki_storage" {
  description = "Flag to determine whether to create Loki Storage components to store logs on S3 bucket."
  type        = bool
  default     = true
}

variable "loki_bucket_name" {
  description = "The name of the S3 bucket where to store Loki chunks."
  type        = string
  default     = "loki-s3-storage"
}

variable "loki_sa" {
  description = "The name of the service account for Loki."
  type        = string
  default     = "loki-sa"
}
