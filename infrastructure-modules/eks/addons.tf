data "aws_eks_cluster" "default" {
  name = "${var.env}-eks-cluster"
}

data "aws_eks_cluster_auth" "default" {
  name = "${var.env}-eks-cluster"
}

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

resource "helm_repository" "cert_manager" {
  name = "jetstack"
  url  = "https://charts.jetstack.io"
}

resource "helm_repository" "external_secrets" {
  name = "external-secrets"
  url  = "https://charts.external-secrets.io"
}

resource "kubernetes_namespace" "cert_manager" {
  metadata {
    name = "cert-manager"
  }
}

resource "helm_release" "cert_manager" {
  name       = "cert-manager"
  chart      = "cert-manager"
  repository = helm_repository.cert_manager.url
  namespace  = kubernetes_namespace.cert_manager.metadata[0].name
  version    = "v1.13.0"
  values = [
    <<EOF
         installCRDs: true
          EOF 
  ]
}

resource "kubernetes_namespace" "external_secrets" {
  metadata {
    name = "external-secrets"
  }
}

resource "helm_release" "external_secrets" {
  name       = "external-secrets"
  chart      = "external-secrets"
  repository = helm_repository.external_secrets.url
  namespace  = kubernetes_namespace.external_secrets.metadata[0].name
  version    = "0.10.0"
}