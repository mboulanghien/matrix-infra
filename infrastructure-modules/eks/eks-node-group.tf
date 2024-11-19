resource "aws_eks_node_group" "eks_node_group" {
  node_group_name = "${var.env}-eks-node-group"
  cluster_name    = aws_eks_cluster.main.name
  version         = var.eks_version
  node_role_arn   = aws_iam_role.eks_node_group_role.arn

  subnet_ids = var.private_subnets_eks_id

  instance_types = var.instance_types
  capacity_type  = var.capacity_type

  scaling_config {
    desired_size = var.desired_size
    max_size     = var.max_size
    min_size     = var.min_size
  }

  update_config {
    max_unavailable = 1
  }

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_node_group_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_ecr_policy
  ]

  tags = {
    Name        = "${var.env}-eks-node-group"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
