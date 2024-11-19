resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.env}-eks-cluster-sg"
  description = "EKS cluster security group"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow API server access (nodes and more)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow cluster API Server to communicate with the worker nodes"
    from_port   = 0
    to_port     = 65535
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
    description = "Allow node-to-node communication and receive communication from Control plane"
    from_port   = 0
    to_port     = 65535
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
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
