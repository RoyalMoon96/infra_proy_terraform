variable "project_name" {
  description = "Nombre base del proyecto"
  type        = string
  default     = "proy-escalable"
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "West US 3"
}

variable "resource_group_name" {
  description = "Nombre del Resource Group"
  type        = string
  default     = "rg-proy-escalable-dev"
}

# Azure credentials (opcional si usas az login)
variable "azure_subscription_id" {
  description = "Azure Subscription ID"
  type        = string
  default     = ""
  sensitive   = true
}

variable "azure_client_id" {
  description = "Azure Client ID (Service Principal)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "azure_client_secret" {
  description = "Azure Client Secret"
  type        = string
  default     = ""
  sensitive   = true
}

variable "azure_tenant_id" {
  description = "Azure Tenant ID"
  type        = string
  default     = ""
  sensitive   = true
}

# Docker Hub credentials
variable "docker_registry_url" {
  description = "URL del registry de Docker"
  type        = string
  default     = "https://index.docker.io"
}

variable "docker_registry_username" {
  description = "Usuario de Docker Hub"
  type        = string
  default     = "diegooa0"
}

variable "docker_registry_password" {
  description = "Token/Password de Docker Hub"
  type        = string
  sensitive   = true
}

# Imágenes Docker
variable "backend_image" {
  description = "Imagen Docker del backend"
  type        = string
  default     = "diegooa0/backend:latest"
}

variable "frontend_image" {
  description = "Imagen Docker del frontend"
  type        = string
  default     = "diegooa0/frontend:latest"
}

# Variables de entorno del Backend
variable "backend_env_vars" {
  description = "Variables de entorno para el backend"
  type        = map(string)
  default = {
    PORT              = "4000"
    DB_HOST           = "proyectofdiegoorozco.mysql.database.azure.com"
    DB_USER           = "DiegoO3"
    DB_PASSWORD       = "Diego,93"
    DB_NAME           = "movie_rental_app"
    DB_PORT           = "3306"
    JWT_SECRET        = "MiSuperSecretoParaTokens123"
    JWT_EXPIRES_IN    = "1d"
  }
}

# App Service Plan SKU
variable "app_service_plan_sku" {
  description = "SKU del App Service Plan"
  type        = string
  default     = "S1"
}

# Autoscaling settings (sensibles para pruebas)
variable "autoscale_min_instances" {
  description = "Número mínimo de instancias"
  type        = number
  default     = 1
}

variable "autoscale_max_instances" {
  description = "Número máximo de instancias"
  type        = number
  default     = 3
}

variable "autoscale_cpu_threshold_scale_out" {
  description = "Porcentaje de CPU para escalar hacia arriba"
  type        = number
  default     = 50  # Muy sensible para pruebas
}

variable "autoscale_cpu_threshold_scale_in" {
  description = "Porcentaje de CPU para escalar hacia abajo"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags para los recursos"
  type        = map(string)
  default = {
    Project     = "Movie Rental App"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}