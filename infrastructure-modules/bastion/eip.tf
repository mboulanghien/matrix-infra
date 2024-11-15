resource "aws_eip" "ec2-bastion-host-eip" {
  tags = {
    Name        = "${var.env}-ec2-bastion-host-eip"
    environment = var.env
    managedBy   = "Terragrunt"
    }
}

resource "aws_eip_association" "ec2-bastion-host-eip-association" {
  instance_id   = aws_instance.ec2-bastion-host.id
  allocation_id = aws_eip.ec2-bastion-host-eip.id
}
