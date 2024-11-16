# Création du cluster EKS
resource "aws_eks_cluster" "eks_cluster" {
  name     = "${var.env}-eks-cluster"
  role_arn = aws_iam_role.eks_cluster_role.arn
  vpc_config {
    subnet_ids = var.private_subnets_eks_id
    security_group_ids = [aws_security_group.eks_cluster_sg.id]
  }
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.eks_vpc_resource_controller_policy
  ]

  tags = {
    Name        = "${var.env}-eks-cluster"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}