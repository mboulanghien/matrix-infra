resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.env}-eks-cluster-sg"
  description = "EKS cluster security group"
  vpc_id      = var.vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.env}-eks-cluster-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_security_group" "eks_node_sg" {
  name        = "${var.env}-eks-node-sg"
  description = "EKS worker node security group"
  vpc_id      = var.vpc_id
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    security_groups = [
      aws_security_group.eks_cluster_sg.id
    ]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.env}-eks-node-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}