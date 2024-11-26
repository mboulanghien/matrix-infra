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
  default     = 2
  type        = number
}

variable "max_size" {
  description = "Maximum number of worker nodes in private subnet."
  default     = 4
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
  default     = ["t2.medium"]
}

variable "private_subnets_eks_id" {
  description = "Set of eks subnets ids."
  type        = list(string)
}

variable "vpc_cidr_block" {
  description = "CIDR (Classless Inter-Domain Routing)"
  type        = string
}

# --- EFS dependencies ---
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

# --- ESO dependencies ---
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

# --- External Secrets dependencies ---
variable "edns_namespace" {
  description = "External DNS neamspace"
  type        = string
  default     = "external-dns"
}

variable "edns_sa" {
  description = "Default service account name for External DNS"
  type        = string
  default     = "external-dns-sa"
}

# --- Cluster Issuer ---
variable "ci_name" {
  description = "Default name for Cluster Issuer"
  type        = string
  default     = "${var.env}-letsencrypt"
}

variable "ci_acme_server" {
  description = "Defautl acme server"
  type        = string
  default     = "https://acme-staging-v02.api.letsencrypt.org/directory"
}

variable "ci_acme_mail" {
  description = "Default acme mail"
  type        = string
  default     = "matrix.datascientest@gmail.com"
}

variable "ci_ingress_class" {
  description = "Default ingress class name"
  type        = string
  default     = "traefik"
}
