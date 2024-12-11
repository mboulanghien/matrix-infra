# --- Data --- #
data "aws_secretsmanager_secret" "gitlab_token" {
  name = "terraform/gitlab-provider-token"
}

data "aws_secretsmanager_secret_version" "gitlab_token_version" {
  secret_id = data.aws_secretsmanager_secret.gitlab_token.id
}

# --- Pod Identity --- #
resource "aws_eks_addon" "pod_identity" {
  cluster_name  = aws_eks_cluster.main.name
  addon_name    = "eks-pod-identity-agent"
  addon_version = "v1.3.4-eksbuild.1"
}

# --- Providers --- #
provider "kubernetes" {
  host                   = data.aws_eks_cluster.default.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.default.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.default.token
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.default.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.default.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.default.token
  }
}

provider "flux" {
  kubernetes = {
    host                   = data.aws_eks_cluster.default.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.default.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.default.token
  }
  git = {
    url = var.flux_git_repository_url
    ssh = {
      username    = "git"
      private_key = tls_private_key.flux_key.private_key_pem
    }
  }
}

provider "gitlab" {
  token = jsondecode(data.aws_secretsmanager_secret_version.gitlab_token_version.secret_string)["GITLAB_TOKEN"]
}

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

# --- External Secrets Operator --- #

resource "kubernetes_namespace" "external_secrets" {
  count = var.create_eso ? 1 : 0
  metadata {
    labels = {
      name = "external-secrets"
    }
    name = "external-secrets"
  }
}

resource "helm_release" "external_secrets_operator" {
  count      = var.create_eso ? 1 : 0
  name       = "external-secrets"
  chart      = "external-secrets"
  repository = "https://charts.external-secrets.io"
  namespace  = kubernetes_namespace.external_secrets[0].metadata[0].name
  version    = "0.10.6"

  values = [
    jsonencode({
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.eso[0].arn
        }
      }
    })
  ]
  depends_on = [kubernetes_namespace.external_secrets]
}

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

# --- Gitlab --- #
resource "tls_private_key" "flux_key" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "gitlab_deploy_key" "this" {
  project  = var.flux_dk_gitlab_project
  title    = "${var.env}-flux-token"
  key      = tls_private_key.flux_key.public_key_openssh
  can_push = true
}

# --- Flux --- #
resource "flux_bootstrap_git" "this" {
  depends_on = [gitlab_deploy_key.this]

  embedded_manifests = true
  path               = var.flux_cluster_path

  components = [
    "source-controller",
    "kustomize-controller",
    "helm-controller",
    "notification-controller"
  ]

  components_extra = [
    "image-reflector-controller",
    "image-automation-controller"
  ]
}

# --- Thanos --- #
# Création du namespace si inexistant
resource "kubernetes_namespace" "thanos" {
  count = var.create_thanos_namespace ? 1 : 0
  metadata {
    labels = {
      name = "monitoring"
    }
    name = "monitoring"
  }
}
resource "kubernetes_service_account" "s3_thanos_sa" {
  metadata {
    name      = var.thanos_sa
    namespace  = kubernetes_namespace.thanos[0].metadata[0].name
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.thanos_role.arn
    }
  }
}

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
      "arn:aws:s3:::${var.aws_s3_bucket_thanos_metrics_matrix_id}",
      "arn:aws:s3:::${var.aws_s3_bucket_thanos_metrics_matrix_id}/*"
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
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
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
  cluster_name    = "${var.env}-eks-cluster"
  namespace  = kubernetes_namespace.thanos[0].metadata[0].name
  service_account = var.thanos_sa
  role_arn        = aws_iam_role.thanos_role.arn
}