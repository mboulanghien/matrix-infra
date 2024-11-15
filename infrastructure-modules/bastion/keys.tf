# Générez une clé privée au format PEM (et OpenSSH).
resource "tls_private_key" "ec2-bastion-host-key-pair" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Créer le fichier pour la clé publique
resource "local_file" "ec2-bastion-host-public-key" {
  depends_on = [ tls_private_key.ec2-bastion-host-key-pair ]
  content    = tls_private_key.ec2-bastion-host-key-pair.public_key_openssh
  filename   = var.ec2-bastion-public-key-path
}

# Créer le fichier sensible pour la clé privée
resource "local_sensitive_file" "ec2-bastion-host-private-key" {
  depends_on      = [ tls_private_key.ec2-bastion-host-key-pair ]
  content         = tls_private_key.ec2-bastion-host-key-pair.private_key_pem
  filename        = var.ec2-bastion-private-key-path
  file_permission = "0600"
}

## Paire de clés AWS SSH
resource "aws_key_pair" "ec2-bastion-host-key-pair" {
  depends_on = [ local_file.ec2-bastion-host-public-key ]
  key_name   = "${var.env}-ec2-bastion-host-key-pair"
  public_key = tls_private_key.ec2-bastion-host-key-pair.public_key_openssh

  tags = {
    Name        = "${var.env}-bastion-ssh"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}
