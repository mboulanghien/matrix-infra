# Générez une clé privée au format PEM (et OpenSSH).
resource "tls_private_key" "ec2-bastion-host-key-pair" {
  algorithm = "RSA"
  rsa_bits = 4096
}

# Créer le fichier pour la clé publique
resource "local_file" "ec2-bastion-host-public-key" {
  depends_on = [ tls_private_key.ec2-bastion-host-key-pair ]
  content = tls_private_key.ec2-bastion-host-key-pair.public_key_openssh
  filename = var.ec2-bastion-public-key-path
}

# Créer le fichier sensible pour la clé privée
resource "local_sensitive_file" "ec2-bastion-host-private-key" {
  depends_on = [ tls_private_key.ec2-bastion-host-key-pair ]
  content = tls_private_key.ec2-bastion-host-key-pair.private_key_pem
  filename = var.ec2-bastion-private-key-path
  file_permission = "0600"
}

## Paire de clés AWS SSH
resource "aws_key_pair" "ec2-bastion-host-key-pair" {
  depends_on = [ local_file.ec2-bastion-host-public-key ]
  key_name = "${var.env}-ec2-bastion-host-key-pair"
  public_key = tls_private_key.ec2-bastion-host-key-pair.public_key_openssh

  tags = {
    Name        = "${var.env}-bastion-ssh"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}


resource "aws_security_group" "ec2-bastion-sg" {
  description = "EC2 Bastion Host Security Group"
  name        = "${var.env}-ec2-bastion-sg"
  vpc_id      = var.vpc_id
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my-ipv4]
    description = "Open to my IP"
  }
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    ipv6_cidr_blocks = ["::/0"]
    description      = "IPv6 route Open to Public Internet"
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "IPv4 route Open to Public Internet"
  }

  tags = {
    Name        = "${var.env}-ec2-bastion-sg"
    environment = var.env
    managedBy   = "Terragrunt"
  }
}

resource "aws_eip" "ec2-bastion-host-eip" {
  tags = {
    Name = "${var.env}-ec2-bastion-host-eip"
    environment = var.env
    managedBy   = "Terragrunt"
    }
}

resource "aws_instance" "ec2-bastion-host" {
    ami = data.aws_ami.amazon-linux-2.id
    instance_type = var.bastion_instance_type
    key_name = aws_key_pair.ec2-bastion-host-key-pair.key_name
    vpc_security_group_ids = [ aws_security_group.ec2-bastion-sg.id ]
    subnet_id = var.public_subnets_id[0]
    root_block_device {
      volume_size = 8
      delete_on_termination = true
      volume_type = "gp2"
      encrypted = true
      tags = {
        Name = "${var.env}-ec2-bastion-host-root-volume"
        environment = var.env
        managedBy   = "Terragrunt"
      }
    }
  
    tags = {
        Name = "${var.env}-ec2-bastion-host"
        environment = var.env
        managedBy   = "Terragrunt"
    }
}

resource "aws_eip_association" "ec2-bastion-host-eip-association" {
    instance_id = aws_instance.ec2-bastion-host.id
    allocation_id = aws_eip.ec2-bastion-host-eip.id
}

