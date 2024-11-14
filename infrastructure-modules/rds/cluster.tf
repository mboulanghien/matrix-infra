resource "aws_rds_cluster" "main" {
  cluster_identifier   = "${var.env}-aurora-cluster"
  availability_zones   = var.availability_zones
  db_subnet_group_name = aws_db_subnet_group.main.name

  engine         = "aurora-postgresql"
  engine_version = "16.1"

  storage_encrypted       = true
  deletion_protection     = var.deletion_protection
  backup_retention_period = var.backup_retention_period
  preferred_backup_window = "05:00-07:00"
  skip_final_snapshot     = true

  network_type           = "IPV4"
  vpc_security_group_ids = [aws_security_group.aurora_sg.id]

  database_name = "${var.env}_${var.db_name}"

  // Auto-managed password by aws secret
  master_username             = var.master_username
  manage_master_user_password = true

  tags = {
    Name        = "${var.env}-aurora-cluster"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
