variable "env" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region for the bucket"
  type        = string
  default     = "eu-west-3"
}

variable "thanos_namespace" {
  description = "Thanos namespace"
  type        = string
  default     = "monitoring"
}

variable "thanos_sa" {
  description = "Service account name for Thanos"
  type        = string
  default     = "thanos-sa"
}

variable "eks_cluster_name" {
  description = "Service account name for Thanos"
  type        = string
  default     = "prod-eks-cluster"
}