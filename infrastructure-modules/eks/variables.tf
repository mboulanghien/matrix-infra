variable "env" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "eks_version" {
  description = "EKS version"
  default     = "1.31"
  type        = string
}

variable "desired_size" {
  description = "Desired number of worker nodes in private subnet"
  default     = 3
  type        = number
}

variable "max_size" {
  description = "Maximum number of worker nodes in private subnet."
  default     = 6
  type        = number
}

variable "min_size" {
  description = "Minimum number of worker nodes in private subnet."
  default     = 2
  type        = number
}

variable "capacity_type" {
  description = "Type of capacity associated with the EKS Node Group"
  default     = "ON_DEMAND"
  type        = string
}

variable "instance_types" {
  description = "Set of instance types associated with the EKS Node Group."
  type        = list(string)
  default     = ["t3a.medium"]
}

variable "private_subnets_eks_id" {
  description = "Set of eks subnets ids."
  type        = list(string)
}

variable "vpc_cidr_block" {
  description = "CIDR (Classless Inter-Domain Routing)"
  type        = string
}

# --- Elastic File System --- #
variable "create_efs" {
  description = "Create EFS CSI Driver"
  type        = bool
  default     = true
}

variable "efs_csi_driver_namespace" {
  description = "EFS CSI Driver namespace"
  type        = string
  default     = "matrix"
}

variable "efs_csi_driver_sa" {
  description = "Service account name for csi driver"
  type        = string
  default     = "efs-csi-controller-sa"
}

variable "aws_efs_file_system_id" {
  description = "Main EFS filesystem ID"
  type        = string
}

variable "zone_a_mount_target_id" {
  description = "Zone A EFS mount target ID"
  type        = string
}

variable "zone_b_mount_target_id" {
  description = "Zone B EFS mount target ID"
  type        = string
}

# --- External Secrets Operator --- #
variable "create_eso" {
  description = "Create External Secrets Operator"
  type        = bool
  default     = true
}

variable "eso_namespace" {
  description = "External Secrets Operator namespace"
  type        = string
  default     = "external-secrets"
}

variable "eso_sa" {
  description = "Default service account name for External Secret Operator"
  type        = string
  default     = "external-secrets"
}

# --- External DNS --- #
variable "create_edns" {
  description = "Create External DNS Operator"
  type        = bool
  default     = true
}

variable "edns_namespace" {
  description = "External DNS namespace"
  type        = string
  default     = "external-dns"
}

variable "edns_sa" {
  description = "Default service account name for External DNS"
  type        = string
  default     = "external-dns-sa"
}

# --- Cert-manager --- #
variable "create_cert_manager" {
  description = "Create Cert Manager"
  type        = bool
  default     = true
}

variable "cert_manager_namespace" {
  description = "Cert-manager namespace"
  type        = string
  default     = "cert-manager"
}

variable "cert_manager_sa" {
  description = "Default service account name for Cert-manager"
  type        = string
  default     = "cert-manager-sa"
}

# --- Flux --- #
variable "flux_git_repository_url" {
  description = "Default git repository URL to watch"
  type        = string
  default     = "ssh://git@gitlab.com/matrix7742243/matrix-platform.git"
}

variable "flux_cluster_path" {
  description = "Default path to sync"
  type        = string
  default     = "clusters/production"
}

# --- Gitlab --- #:
variable "flux_dk_gitlab_project" {
  description = "The GitLab project in which deploy key must be created"
  sensitive   = true
  type        = string
  default     = "matrix7742243/matrix-platform"
}
