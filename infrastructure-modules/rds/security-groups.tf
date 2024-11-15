resource "aws_security_group" "aurora_sg" {
  description = "Allow PostgreSQL access from Synapse servers"
  name        = "${var.env}-aurora-sg"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.aurora_proxy_sg.id]
    description     = "Allow Aurora access from Proxy"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env}-aurora-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}


resource "aws_security_group" "aurora_proxy_sg" {
  name        = "${var.env}-aurora-proxy-sg"
  description = "Allow Postgres traffic to rds from proxy"
  vpc_id      = var.vpc_id

  // TODO EKS SG
  //     security_groups = [aws_security_group.eks_sg.id]

  ingress {
    description = "TLS from EKS"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name        = "${var.env}-aurora-proxy-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
