output "aws_efs_file_system_id" {
  value = aws_efs_file_system.main.id
}

output "zone_a_mount_target_id" {
  value = aws_efs_mount_target.zone_a.id
}

output "zone_b_mount_target_id" {
  value = aws_efs_mount_target.zone_b.id
}
