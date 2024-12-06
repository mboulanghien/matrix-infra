data "aws_caller_identity" "current" {}

resource "aws_kms_key" "eks_etcd_encryption" {
  description             = "KMS key for EKS etcd secrets encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 20
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowRootAccess"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "eks_etcd_alias" {
  name          = "alias/${var.env}-eks-etcd-key-encryption"
  target_key_id = aws_kms_key.eks_etcd_encryption.id
}

resource "aws_iam_role" "eks_role_key" {
  name = "${var.env}-eks-role-key"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "eks_kms_policy" {
  name        = "${var.env}-eks-kms-policy"
  description = "Policy to allow EKS to use the KMS key for encryption"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.eks_etcd_encryption.arn
      }
    ]
  })
}

resource "aws_iam_policy_attachment" "eks_kms_policy_attachment" {
  name       = "${var.env}-eks-kms-policy-attachment"
  policy_arn = aws_iam_policy.eks_kms_policy.arn
  roles      = [aws_iam_role.eks_role_key.name]
}
