resource "aws_rds_cluster_instance" "aurora_writer" {
  identifier           = "${var.env}-aurora-cluster-instance-1"
  cluster_identifier   = aws_rds_cluster.main.id
  instance_class       = var.instance_class
  engine               = aws_rds_cluster.main.engine
  publicly_accessible  = false
  db_subnet_group_name = aws_db_subnet_group.main.name

  tags = {
    Name        = "${var.env}-aurora-writer"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_rds_cluster_instance" "aurora_reader" {
  identifier           = "${var.env}-aurora-cluster-instance-2"
  cluster_identifier   = aws_rds_cluster.main.id
  instance_class       = var.instance_class
  engine               = aws_rds_cluster.main.engine
  publicly_accessible  = false
  db_subnet_group_name = aws_db_subnet_group.main.name

  tags = {
    Name        = "${var.env}-aurora-reader"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
