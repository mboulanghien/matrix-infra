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
