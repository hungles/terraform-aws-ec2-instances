variable "environment" {
  description = "Entorno de la aplicación (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_id" {
  description = "ID de la VPC donde se crearán los recursos"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR block permitido para SSH (ej: 10.0.0.0/8 o tu IP pública)"
  type        = string
  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "El ssh_allowed_cidr debe ser un CIDR válido."
  }
}

variable "instance_type" {
  description = "Tipo de instancia EC2 a crear"
  type        = string
  default     = "t3.micro"
}

variable "security_group_name" {
  description = "Nombre del grupo de seguridad"
  type        = string
  default     = "app-sg"
}

variable "subnet_ids" {
  description = "Lista de IDs de subredes privadas donde se puede crear la instancia"
  type        = list(string)
  validation {
    condition     = length(var.subnet_ids) > 0
    error_message = "Debe proporcionar al menos una subred."
  }
}
