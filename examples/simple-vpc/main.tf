# Crear instancias EC2 dinámicamente desde los archivos de configuración
module "app_servers" {
  for_each = local.instance_configs
  source   = "../.."

  environment   = var.environment
  instance_type = each.value.instance_type
  vpc_id        = var.vpc_id

  # Asignar subred dinámicamente (privada o pública según config)
  subnet_ids          = [each.value.subnet_id]
  security_group_name = each.value.security_group_name
  # Permitir SSH desde cualquier lado (cambiar según necesidad)
  ssh_allowed_cidr = "0.0.0.0/0"
}