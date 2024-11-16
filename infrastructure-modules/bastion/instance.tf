resource "aws_instance" "ec2-bastion-host" {
  ami                    = data.aws_ami.amazon-linux-2.id
  instance_type          = var.bastion_instance_type
  key_name               = aws_key_pair.ec2-bastion-host-key-pair.key_name
  vpc_security_group_ids = [aws_security_group.ec2-bastion-sg.id]
  subnet_id              = var.public_subnets_id[0]

  root_block_device {
    volume_size           = 8
    delete_on_termination = true
    volume_type           = "gp2"
    encrypted             = true
    tags = {
      Name        = "${var.env}-ec2-bastion-host-root-volume"
      environment = var.env
      managedBy   = "Terragrunt"
    }
  }

  # Token obligatoire pour IMDS v2
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  tags = {
    Name        = "${var.env}-ec2-bastion-host"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
