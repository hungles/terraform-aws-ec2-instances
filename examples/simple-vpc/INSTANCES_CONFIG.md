# Configuración Dinámica de Instancias EC2

## Cómo Funciona

Esta configuración permite crear múltiples instancias EC2 dinámicamente leyendo archivos de configuración JSON.

### Estructura de Directorios

```
instances_config/
├── backend-01.json      # Instancia privada
├── web-01.json          # Instancia pública
└── database-01.json     # Instancia privada
```

### Formato de Archivo de Configuración JSON

```json
{
  "instance_type": "t3.micro",
  "is_private": true,
  "root_volume_size": 20,
  "root_volume_type": "gp3",
  "tags": {
    "Name": "mi-servidor",
    "Role": "backend"
  }
}
```

**Propiedades:**
- `instance_type` (requerido): t3.micro, t3.small, t2.medium, etc.
- `is_private` (opcional, default=true): true para subred privada, false para pública
- `root_volume_size` (opcional, default=20): Tamaño en GB
- `root_volume_type` (opcional, default=gp3): Tipo de volumen (gp3, gp2, io1, etc.)
- `tags` (opcional): Tags personalizados para la instancia

### Flujo de Ejecución

1. **locals.tf** lee todos los archivos `.json` de `instances_config/`
2. Asigna subredes dinámicamente (rotando entre disponibles)
3. **data.tf** obtiene todas las subredes privadas y públicas de la VPC
4. **main.tf** crea las instancias en un bucle usando `for_each`

### Ejemplo: Agregar Nueva Instancia

Crea un archivo `instances_config/cache-01.json`:

```json
{
  "instance_type": "t3.small",
  "is_private": false,
  "tags": {
    "Name": "cache-server",
    "Role": "cache"
  }
}
```

Luego ejecuta:
```bash
terraform plan
terraform apply
```

### Verificar Configuración

```bash
terraform output instance_details
terraform output config_summary
```

### Notas Importantes

- Las subredes se asignan de forma **rotativa**: si hay 3 instancias privadas y 2 subredes privadas, se distribuyen así: inst1→subnet1, inst2→subnet2, inst3→subnet1
- El orden de asignación depende del nombre alfabético del archivo JSON
- Para cambiar CIDR permitido para SSH, modifica `ssh_allowed_cidr` en `main.tf`
