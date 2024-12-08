resource "aws_efs_file_system" "main" {
  creation_token = "${var.env}-efs"

  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"
  encrypted        = true

  tags = {
    Name        = "${var.env}-efs"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_efs_mount_target" "zone_a" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.private_subnets_eks_id[0]
  security_groups = [aws_security_group.allow_nfs.id]
}

resource "aws_efs_mount_target" "zone_b" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.private_subnets_eks_id[1]
  security_groups = [aws_security_group.allow_nfs.id]
}
