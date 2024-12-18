# --- External DNS --- #
resource "kubernetes_namespace" "external_dns" {
  count = var.create_edns ? 1 : 0

  metadata {
    labels = {
      name = var.edns_namespace
    }
    name = var.edns_namespace
  }
}

resource "helm_release" "external_dns" {
  count = var.create_edns ? 1 : 0

  name       = "external-dns"
  namespace  = "external-dns"
  wait       = true
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  version    = "1.15.0"

  values = [
    jsonencode({
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.external_dns[0].arn
        }
        create = true
        name   = var.edns_sa
      }
    })
  ]
  depends_on = [kubernetes_namespace.external_dns[0]]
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


# --- Cert-manager --- #

resource "kubernetes_namespace" "cert_manager" {
  count = var.create_cert_manager ? 1 : 0

  metadata {
    labels = {
      name = var.cert_manager_namespace
    }
    name = var.cert_manager_namespace
  }
}

resource "helm_release" "cert_manager" {
  count = var.create_cert_manager ? 1 : 0

  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = "v1.16.2"
  namespace        = var.cert_manager_namespace
  create_namespace = false

  set {
    name  = "installCRDs"
    value = "true"
  }

  values = [
    jsonencode({
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.cert_manager[0].arn
        }
        create = true
        name   = var.cert_manager_sa
      }
    })
  ]
  depends_on = [kubernetes_namespace.external_dns[0]]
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
