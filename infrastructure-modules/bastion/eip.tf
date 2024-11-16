resource "aws_eip" "ec2_bastion_host_eip" {
  tags = {
    Name        = "${var.env}-ec2-bastion-host-eip"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_eip_association" "ec2_bastion_host_eip_association" {
  instance_id   = aws_instance.ec2_bastion_host.id
  allocation_id = aws_eip.ec2_bastion_host_eip.id
}
