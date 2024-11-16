# Générez une clé privée au format PEM (et OpenSSH).
resource "tls_private_key" "ec2_bastion_host_key_pair" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Créer le fichier pour la clé publique
resource "local_file" "ec2_bastion_host_public_key" {
  depends_on = [tls_private_key.ec2_bastion_host_key_pair]
  content    = tls_private_key.ec2_bastion_host_key_pair.public_key_openssh
  filename   = var.ec2_bastion_public_key_path
}

# Créer le fichier sensible pour la clé privée
resource "local_sensitive_file" "ec2_bastion_host_private_key" {
  depends_on      = [tls_private_key.ec2_bastion_host_key_pair]
  content         = tls_private_key.ec2_bastion_host_key_pair.private_key_pem
  filename        = var.ec2_bastion_private_key_path
  file_permission = "0600"
}

## Paire de clés AWS SSH
resource "aws_key_pair" "ec2_bastion_host_key_pair" {
  depends_on = [local_file.ec2_bastion_host_public_key]
  key_name   = "${var.env}-ec2-bastion-host-key-pair"
  public_key = tls_private_key.ec2_bastion_host_key_pair.public_key_openssh

  tags = {
    Name        = "${var.env}-bastion-ssh"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
