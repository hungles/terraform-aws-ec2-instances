# main.tf (Módulo EC2)

# ------------------------------------------------------------------------------
# Security Group para la Instancia
# ------------------------------------------------------------------------------
resource "aws_security_group" "this" {
  name        = var.security_group_name
  description = "Security Group para servidores de aplicacion en ${var.environment}"
  vpc_id      = var.vpc_id

  # Regla de entrada: SSH seguro (solo desde el CIDR permitido)
  ingress {
    description = "SSH de forma segura"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # Regla de salida: Permitir todo el tráfico saliente (necesario para actualizaciones a través de NAT)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "sg-${var.environment}-app"
    Environment = var.environment
  }
}

# ------------------------------------------------------------------------------
# Instancia EC2 en Subred Privada
# ------------------------------------------------------------------------------
# Buscamos la última versión de la AMI oficial de Amazon Linux 2023 de manera dinámica
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "this" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  # Selecciona dinámicamente la primera subred privada de la lista provista
  subnet_id              = var.subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.this.id]

  tags = {
    Name        = "ec2-${var.environment}-app-server"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}