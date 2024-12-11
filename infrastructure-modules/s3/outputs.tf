output "aws_s3_bucket_thanos_metrics_matrix_id" {
  description = "The ID of the created S3 for Thanos in AWS."
  value       = aws_s3_bucket.thanos_metrics_matrix.id
}