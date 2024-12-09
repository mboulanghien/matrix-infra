resource "aws_s3_bucket" "thanos_metrics_matrix" {
  bucket = "thanos-metrics-matrix"

  tags = {
    Name        = "${var.env}-thanos-metrics-matrix"
    environment = var.env
    managedBy   = "Terraform"
  }
}