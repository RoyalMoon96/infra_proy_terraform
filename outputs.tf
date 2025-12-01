output "resource_group_name" {
  description = "Nombre del Resource Group"
  value       = azurerm_resource_group.main.name
}

output "app_service_plan_id" {
  description = "ID del App Service Plan"
  value       = module.app_service_plan.id
}

output "backend_url" {
  description = "URL del backend"
  value       = module.backend_webapp.default_hostname
}

output "frontend_url" {
  description = "URL del frontend"
  value       = module.frontend_webapp.default_hostname
}

output "backend_webapp_name" {
  description = "Nombre de la Web App del backend"
  value       = module.backend_webapp.name
}

output "frontend_webapp_name" {
  description = "Nombre de la Web App del frontend"
  value       = module.frontend_webapp.name
}

output "autoscale_settings_id" {
  description = "ID de la configuración de autoscaling"
  value       = module.backend_autoscale.id
}