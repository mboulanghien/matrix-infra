resource "aws_db_instance" "main" {
  identifier        = "${var.env}-rds-instance"
  engine            = "postgres"
  engine_version    = "16"
  instance_class    = var.instance_class
  allocated_storage = 20
  storage_type      = "gp2"
  db_name           = "archive"
  username          = var.master_username
  password          = random_password.generated_password.result

  multi_az               = false
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  network_type           = "IPV4"

  parameter_group_name = aws_db_parameter_group.main.name

  deletion_protection     = var.deletion_protection
  backup_window           = "05:00-07:00"
  apply_immediately       = true
  backup_retention_period = var.backup_retention_period
  skip_final_snapshot     = true

  depends_on = [aws_secretsmanager_secret.rds_credentials]

  tags = {
    Name        = "${var.env}-rds-instance"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_db_instance" "replica" {
  count                  = var.create_replica ? 1 : 0
  identifier             = "${var.env}-rds-replica"
  instance_class         = var.instance_class
  engine                 = aws_db_instance.main.engine
  replicate_source_db    = aws_db_instance.main.identifier
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot    = true

  tags = {
    Name        = "${var.env}-rds-replica"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_db_parameter_group" "main" {
  name        = "${var.env}-rds-param-group"
  family      = "postgres16"
  description = "Parameter group for RDS PostgreSQL"

  parameter {
    name  = "client_encoding"
    value = "utf8"
  }
}
