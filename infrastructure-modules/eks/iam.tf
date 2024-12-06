resource "aws_iam_role" "eks_cluster_role" {
  name = "${var.env}-eks-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "eks_vpc_resource_controller_policy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
}

resource "aws_iam_role" "eks_node_group_role" {
  name = "${var.env}-eks-node-group-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eks_node_group_policy" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_ecr_policy" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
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

# --- EKS Pod Identities : External Secrets Operator --- #

resource "aws_iam_role" "eso" {
  count       = var.create_eso ? 1 : 0
  name        = "${var.env}-eks-pod-eso-role"
  description = "Allow EKS pods to access Secrets"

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

resource "aws_iam_policy" "secrets_read_only" {
  name        = "${var.env}-secrets-read-only"
  description = "Policy to allow read-only access to AWS Secrets Manager"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "secretsmanager:GetResourcePolicy",
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
          "secretsmanager:ListSecrets",
          "secretsmanager:ListSecretVersionIds"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eso" {
  count      = var.create_eso ? 1 : 0
  policy_arn = aws_iam_policy.secrets_read_only.arn
  role       = aws_iam_role.eso[0].name
}

resource "aws_eks_pod_identity_association" "eso_role" {
  count           = var.create_eso ? 1 : 0
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.eso_namespace
  service_account = var.eso_sa
  role_arn        = aws_iam_role.eso[0].arn
}

# --- EKS Pod Identities : External DNS --- #
resource "aws_iam_role" "external_dns" {
  count       = var.create_edns ? 1 : 0
  name        = "${var.env}-eks-pod-external-dns-role"
  description = "Allow EDNS pods to access Route 53"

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

resource "aws_iam_policy" "eks_external_dns_policy" {
  name        = "${var.env}-eks-external-dns-policy"
  description = "Policy to allow EDNS pods to use Route 53"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" : "Allow",
        "Action" : [
          "route53:ChangeResourceRecordSets"
        ],
        "Resource" : [
          "arn:aws:route53:::hostedzone/*"
        ]
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "route53:ListHostedZones",
          "route53:ListResourceRecordSets",
          "route53:ListTagsForResource"
        ],
        "Resource" : [
          "*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  count      = var.create_edns ? 1 : 0
  policy_arn = aws_iam_policy.eks_external_dns_policy.arn
  role       = aws_iam_role.external_dns[0].name
}

resource "aws_eks_pod_identity_association" "external_dns_role" {
  count           = var.create_edns ? 1 : 0
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.edns_namespace
  service_account = var.edns_sa
  role_arn        = aws_iam_role.external_dns[0].arn
}

# --- EKS Pod Identities : Cert-manager --- #

resource "aws_iam_role" "cert_manager" {
  count       = var.create_cert_manager ? 1 : 0
  name        = "${var.env}-eks-pod-cert-manager-role"
  description = "Allow cert-manager pods pods to access Route 53"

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

resource "aws_iam_policy" "eks_cert_manager_policy" {
  name        = "${var.env}-eks-cert-manager-policy"
  description = "Policy to allow cert-manager pods to use Route 53"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" : "Allow",
        "Action" : "route53:GetChange",
        "Resource" : "arn:aws:route53:::change/*"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets"
        ],
        "Resource" : "arn:aws:route53:::hostedzone/*"
      },
      {
        "Effect" : "Allow",
        "Action" : "route53:ListHostedZonesByName",
        "Resource" : "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cert_manager" {
  count      = var.create_cert_manager ? 1 : 0
  policy_arn = aws_iam_policy.eks_cert_manager_policy.arn
  role       = aws_iam_role.cert_manager[0].name
}

resource "aws_eks_pod_identity_association" "cert_manager_role" {
  count           = var.create_cert_manager ? 1 : 0
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.cert_manager_namespace
  service_account = var.cert_manager_sa
  role_arn        = aws_iam_role.cert_manager[0].arn
}
