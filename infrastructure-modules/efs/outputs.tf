output "aws_efs_file_system_id" {
  description = "The ID of the created EFS (Elastic File System) in AWS."
  value       = aws_efs_file_system.main.id
}

output "zone_a_mount_target_id" {
  description = "The Mount Target ID for Availability Zone A in the EFS setup."
  value       = aws_efs_mount_target.zone_a.id
}

output "zone_b_mount_target_id" {
  description = "The Mount Target ID for Availability Zone B in the EFS setup."
  value       = aws_efs_mount_target.zone_b.id
}
