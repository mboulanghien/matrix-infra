resource "aws_s3_bucket" "thanos_metrics" {
  bucket = "thanos-metrics-bucket"

  lifecycle {
    prevent_destroy = true
  }
  
  tags = {
    Name        = "${var.env}-thanos-metrics"
    environment = var.env
    managedBy   = "Terraform"
  }
}

resource "kubernetes_service_account" "s3_thanos_sa" {
  metadata {
    name      = var.thanos_sa
    namespace = var.thanos_namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.thanos_role.arn
    }
  }
}

# resource "aws_s3_bucket_versioning" "versioning" {
#   bucket = aws_s3_bucket.thanos_metrics.id

#   versioning_configuration {
#     status = "Enabled"
#   }
# }

# resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
#   bucket = aws_s3_bucket.thanos_metrics.id

#   rule {
#     apply_server_side_encryption_by_default {
#       sse_algorithm = "AES256"
#     }
#   }
# }

# Créer une politique IAM pour le rôle
data "aws_iam_policy_document" "thanos_bucket_access" {
  statement {
    sid       = "AllowThanosReadWrite"
    effect    = "Allow"
    actions   = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket"
    ]
    resources = [
      "arn:aws:s3:::${aws_s3_bucket.thanos_metrics.id}",
      "arn:aws:s3:::${aws_s3_bucket.thanos_metrics.id}/*"
    ]
  }
}

resource "aws_iam_policy" "thanos_bucket_policy" {
  name        = "${var.env}-thanos-bucket-policy"
  description = "Policy for Thanos to access S3 bucket"
  policy      = data.aws_iam_policy_document.thanos_bucket_access.json
}

# Créer un rôle IAM pour Thanos
resource "aws_iam_role" "thanos_role" {
  name               = "${var.env}-thanos-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attacher la politique au rôle IAM
resource "aws_iam_role_policy_attachment" "thanos_policy_attachment" {
  role       = aws_iam_role.thanos_role.name
  policy_arn = aws_iam_policy.thanos_bucket_policy.arn
}

resource "aws_eks_pod_identity_association" "thanos_identity_role" {
  cluster_name    = var.eks_cluster_name
  namespace       = var.thanos_namespace
  service_account = var.thanos_sa
  role_arn        = aws_iam_role.thanos_role.arn
}