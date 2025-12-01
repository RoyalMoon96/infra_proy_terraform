variable "name" {
  description = "Nombre de la Web App"
  type        = string
}

variable "resource_group_name" {
  description = "Nombre del Resource Group"
  type        = string
}

variable "location" {
  description = "Ubicación de Azure"
  type        = string
}

variable "app_service_plan_id" {
  description = "ID del App Service Plan"
  type        = string
}

variable "docker_image" {
  description = "Nombre de la imagen Docker (usuario/imagen:tag)"
  type        = string
}

variable "docker_registry_url" {
  description = "URL del Docker Registry"
  type        = string
  default     = "https://index.docker.io"
}

variable "docker_registry_username" {
  description = "Usuario del Docker Registry"
  type        = string
}

variable "docker_registry_password" {
  description = "Password/Token del Docker Registry"
  type        = string
  sensitive   = true
}

variable "app_settings" {
  description = "Variables de entorno de la aplicación"
  type        = map(string)
  default     = {}
}

variable "cors_allowed_origins" {
  description = "Orígenes permitidos para CORS"
  type        = list(string)
  default     = ["*"]
}

variable "tags" {
  description = "Tags para el recurso"
  type        = map(string)
  default     = {}
}