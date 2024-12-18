# --- EFS CSI Driver --- #
data "aws_eks_cluster" "default" {
  name = aws_eks_cluster.main.name
}

data "aws_eks_cluster_auth" "default" {
  name = aws_eks_cluster.main.name
}

resource "kubernetes_namespace" "matrix" {
  metadata {
    labels = {
      name = "matrix"
    }
    name = "matrix"
  }
}

resource "helm_release" "efs_csi_driver" {
  count = var.create_efs ? 1 : 0
  name  = "aws-efs-csi-driver"

  repository = "https://kubernetes-sigs.github.io/aws-efs-csi-driver/"
  chart      = "aws-efs-csi-driver"
  namespace  = "matrix"
  version    = "3.0.8"

  set {
    name  = "controller.serviceAccount.name"
    value = "efs-csi-controller-sa"
  }

  set {
    name  = "controller.serviceAccount.create"
    value = "true"
  }

  set {
    name  = "controller.replicaCount"
    value = 1
  }

  depends_on = [
    var.zone_a_mount_target_id,
    var.zone_b_mount_target_id,
    kubernetes_namespace.matrix
  ]
}

# --- Storage class --- #
resource "kubernetes_storage_class_v1" "efs" {
  count = var.create_efs ? 1 : 0
  metadata {
    name = "efs"
  }

  storage_provisioner = "efs.csi.aws.com"

  parameters = {
    provisioningMode = "efs-ap"
    fileSystemId     = var.aws_efs_file_system_id
    directoryPerms   = "700"
  }

  mount_options = ["iam"]

  depends_on = [helm_release.efs_csi_driver]
}

# --- EKS Pod Identities : EFS CSI Driver --- #
resource "aws_iam_role" "efs_csi_driver" {
  count       = var.create_efs ? 1 : 0
  name        = "${var.env}-eks-pod-efs-role"
  description = "Allow EKS pods to access EFS"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_eks_pod_identity_association" "efs_csi_driver" {
  count           = var.create_efs ? 1 : 0
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.efs_csi_driver_namespace
  service_account = var.efs_csi_driver_sa
  role_arn        = aws_iam_role.efs_csi_driver[0].arn
}

resource "aws_iam_role_policy_attachment" "efs_csi_driver" {
  count      = var.create_efs ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEFSCSIDriverPolicy"
  role       = aws_iam_role.efs_csi_driver[0].name
}

# --- S3 : Loki storage --- #
resource "kubernetes_namespace" "monitoring" {
  metadata {
    labels = {
      name = var.monitoring_namespace
    }
    name = var.monitoring_namespace
  }
}

resource "aws_s3_bucket" "loki_storage" {
  bucket = "${var.env}-${var.loki_bucket_name}"

  tags = {
    Name        = "${var.env}-loki-bucket"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "kubernetes_service_account" "loki_service_account" {
  metadata {
    name      = var.loki_sa
    namespace = var.monitoring_namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.loki_storage[0].arn
    }
  }
}

# --- EKS Pod Identities : S3 - Loki --- #

resource "aws_iam_role" "loki_storage" {
  count       = var.create_loki_storage ? 1 : 0
  name        = "${var.env}-loki-s3-storage-role"
  description = "Allow Loki pods to access S3"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "loki_storage_policy" {
  name        = "${var.env}-loki-s3-storage-policy"
  description = "Policy to allow Loki pods to access S3"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" : "Allow",
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        "Resource" : [
          aws_s3_bucket.loki_storage.arn,
          "${aws_s3_bucket.loki_storage.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "loki_storage" {
  count      = var.create_loki_storage ? 1 : 0
  policy_arn = aws_iam_policy.loki_storage_policy.arn
  role       = aws_iam_role.loki_storage[0].name
}

resource "aws_eks_pod_identity_association" "loki_storage" {
  count           = var.create_loki_storage ? 1 : 0
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.monitoring_namespace
  service_account = var.loki_sa
  role_arn        = aws_iam_role.loki_storage[0].arn
}
