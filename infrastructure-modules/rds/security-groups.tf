resource "aws_security_group" "rds_sg" {
  description = "Allow PostgreSQL access from Synapse servers"
  name        = "${var.env}-rdss-sg"
  vpc_id      = var.vpc_id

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
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env}-rds-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}


resource "aws_security_group" "rds_proxy_sg" {
  name        = "${var.env}-rds-proxy-sg"
  description = "Allow Postgres traffic to rds from proxy"
  vpc_id      = var.vpc_id

  # TODO EKS SG
  #     security_groups = [aws_security_group.eks_sg.id]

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
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env}-rds-proxy-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
