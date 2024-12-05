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
