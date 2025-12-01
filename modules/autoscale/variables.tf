variable "name" {
  description = "Nombre de la configuración de autoscaling"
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

variable "target_resource_id" {
  description = "ID del recurso a escalar (App Service Plan)"
  type        = string
}

variable "min_instances" {
  description = "Número mínimo de instancias"
  type        = number
  default     = 1
}

variable "max_instances" {
  description = "Número máximo de instancias"
  type        = number
  default     = 3
}

variable "default_instances" {
  description = "Número por defecto de instancias"
  type        = number
  default     = 1
}

variable "cpu_threshold_scale_out" {
  description = "Umbral de CPU para escalar hacia arriba (%)"
  type        = number
  default     = 70
}

variable "cpu_threshold_scale_in" {
  description = "Umbral de CPU para escalar hacia abajo (%)"
  type        = number
  default     = 30
}

variable "notification_emails" {
  description = "Emails para notificaciones de autoscaling"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags para el recurso"
  type        = map(string)
  default     = {}
}