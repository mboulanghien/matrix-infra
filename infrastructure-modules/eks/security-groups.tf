resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.env}-eks-cluster-sg"
  description = "EKS cluster security group"
  vpc_id      = var.vpc_id
  # Autoriser le trafic entre les nœuds du cluster
  ingress {
    description      = "Allow node-to-node communication"
    from_port        = 0
    to_port          = 65535
    protocol         = "-1"
    cidr_blocks      = var.vpc_cidr_block
  }

  # Autoriser l'accès au serveur API du cluster (port 443)
  ingress {
    description      = "Allow API server access"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"] 
  }

  # Règle egress (sortie)
  egress {
    description      = "Allow all outbound traffic"
    from_port        = 0
    to_port          = 65535
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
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
  # Autoriser le trafic interne entre les nœuds
  ingress {
    description      = "Allow node-to-node communication"
    from_port        = 0
    to_port          = 65535
    protocol         = "-1"
    security_groups  = [aws_security_group.eks_cluster_sg.id]
  }

  # Autoriser le trafic sortant vers l'API du cluster
  ingress {
    description      = "Allow access to EKS API server"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    security_groups  = [aws_security_group.eks_cluster_sg.id]
  }

  # Autoriser tout le trafic sortant
  egress {
    description      = "Allow all outbound traffic"
    from_port        = 0
    to_port          = 65535
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.env}-eks-node-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}