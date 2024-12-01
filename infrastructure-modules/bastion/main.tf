resource "aws_instance" "ssm_ec2" {
  ami                         = data.aws_ami.amazon_linux_2.id # Amazon Linux 2 AMI
  instance_type               = var.ssm_instance_type
  subnet_id                   = var.public_subnets_id[0]
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.ssm_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ssm_profile.name

  tags = {
    Name        = "${var.env}-ec2-bastion-host"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
