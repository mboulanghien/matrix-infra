resource "aws_db_subnet_group" "main" {
  name       = "${var.env}-${var.subnet_group_name}"
  subnet_ids = var.db_subnet_ids

  tags = {
    Name        = "${var.env}-db-subnet-group"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
