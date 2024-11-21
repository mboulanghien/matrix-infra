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

  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora_pg_params.name

  network_type           = "IPV4"
  vpc_security_group_ids = [aws_security_group.aurora_sg.id]

  database_name = "${var.env}_${var.db_name}"

  # Auto-managed password by aws secret
  master_username             = var.master_username
  master_password             = random_password.generated_password.result
  manage_master_user_password = false

  tags = {
    Name        = "${var.env}-aurora-cluster"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_rds_cluster_parameter_group" "aurora_pg_params" {
  name        = "${var.env}-aurora-pg-params"
  family      = "aurora-postgresql" 
  description = "Add parameter group for Aurora PostgreSQL"

  parameter {
    name  = "locale"
    value = "C"
  }

  parameter {
    name  = "client_encoding"
    value = "UTF8"  # Spécifie l'encodage des données envoyées par le client
  }
}
