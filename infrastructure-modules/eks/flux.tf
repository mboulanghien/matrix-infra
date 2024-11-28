provider "flux" {
  kubernetes = {
    host                   = data.aws_eks_cluster.default.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.default.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.default.token
  }
  git = {
    url = "ssh://git@gitlab.com/matrix7742243/matrix-platform.git"
    ssh = {
      username    = "git"
      private_key = tls_private_key.flux_key.private_key_pem
    }
  }
}

provider "gitlab" {
  token = var.gitlab_token
}

resource "tls_private_key" "flux_key" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "gitlab_deploy_key" "this" {
  project  = "matrix7742243/matrix-platform"
  title    = "Flux"
  key      = tls_private_key.flux_key.public_key_openssh
  can_push = true
}

variable "gitlab_token" {
  description = "The GitLab token to use for authenticating against the GitLab API."
  sensitive   = true
  type        = string
  default     = "glpat-nKc5weie9BD74SCnUkde"
}

resource "flux_bootstrap_git" "this" {
  depends_on = [gitlab_deploy_key.this]

  embedded_manifests = true
  path               = "clusters/production"

  components         = [
    "source-controller",
    "kustomize-controller",
    "helm-controller",
    "notification-controller"
  ]

  components_extra   = [
    "image-reflector-controller",
    "image-automation-controller"
  ]

}