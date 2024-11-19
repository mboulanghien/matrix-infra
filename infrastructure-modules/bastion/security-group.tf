resource "aws_security_group" "ec2_bastion_sg" {
  description = "EC2 Bastion Host Security Group"
  name        = "${var.env}-ec2-bastion-sg"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH traffic from a list of authorized IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.authorized_ips
  }

  egress {
    description = "All traffic"
    from_port   = 0
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "PostgreSQL traffic to RDS"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env}-ec2-bastion-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
