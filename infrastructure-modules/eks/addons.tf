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
  name = "aws-efs-csi-driver"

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

  depends_on = [
    var.zone_a_mount_target_id,
    var.zone_b_mount_target_id,
    kubernetes_namespace.matrix
  ]
}

# --- Storage class --- #
resource "kubernetes_storage_class_v1" "efs" {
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
  metadata {
    labels = {
      name = "external-secrets"
    }
    name = "external-secrets"
  }
}

resource "helm_release" "external_secrets_operator" {
  name       = "external-secrets"
  chart      = "external-secrets"
  repository = "https://charts.external-secrets.io"
  namespace  = kubernetes_namespace.external_secrets.metadata[0].name
  version    = "0.10.6"

  values = [
    jsonencode({
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.eso.arn
        }
      }
    })
  ]
  depends_on = [kubernetes_namespace.external_secrets]
}

# --- Cert Manager --- #

resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = "v1.16.2"
  namespace        = "cert-manager"
  create_namespace = true

  set {
    name  = "installCRDs"
    value = "true"
  }
}

# --- Cluster Issuer --- #
resource "kubernetes_manifest" "cluster_issuer" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "ClusterIssuer"
    metadata = {
      name = "${var.env}-${var.ci_name}"
    }
    spec = {
      acme = {
        server = var.ci_acme_server
        email  = var.ci_acme_mail
        privateKeySecretRef = {
          name = "letsencrypt-key"
        }
        solvers = [{
          http01 = {
            ingress = {
              class = var.ci_ingress_class
            }
          }
        }]

      }
    }
  }
}

# --- External DNS --- #
resource "kubernetes_namespace" "external_dns" {
  metadata {
    labels = {
      name = "external-dns"
    }
    name = "external-dns"
  }
}

resource "helm_release" "external_dns" {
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
          "eks.amazonaws.com/role-arn" = aws_iam_role.external_dns.arn
        }
        create = true
        name   = "external-dns-sa"
      }
    })
  ]
  depends_on = [kubernetes_namespace.external_dns]
}

# --- Traefik --- #
resource "helm_release" "traefik" {
  name             = "traefik"
  repository       = "https://helm.traefik.io/traefik"
  chart            = "traefik"
  namespace        = "traefik"
  create_namespace = true
  version          = "33.0.0"

  set {
    name  = "dashboard.enabled"
    value = "false"
  }

  values = [
    jsonencode({
      service = {
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-type"   = "nlb"
          "service.beta.kubernetes.io/aws-load-balancer-scheme" = "internet-facing"
        }
      }
    })
  ]
  depends_on = [helm_release.external_dns]
}
