resource "aws_security_group" "aurora_sg" {
  description = "Allow PostgreSQL access from Synapse servers"
  name        = "${var.env}-aurora-sg"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Postgres trafic from RDS Proxy"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.aurora_proxy_sg.id]
  }

  egress {
    description = "All trafic"
    from_port   = 0
    to_port     = 443
    protocol    = "tcp"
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
    description = "Postgres trafic from EKS"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All trafic"
    from_port   = 0
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env}-aurora-proxy-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
