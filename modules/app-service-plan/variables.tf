variable "name" {
  description = "Nombre del App Service Plan"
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

variable "sku_name" {
  description = "SKU del App Service Plan"
  type        = string
  default     = "S1"
}

variable "tags" {
  description = "Tags para el recurso"
  type        = map(string)
  default     = {}
}