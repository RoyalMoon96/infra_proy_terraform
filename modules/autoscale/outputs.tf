output "id" {
  description = "ID de la configuración de autoscaling"
  value       = azurerm_monitor_autoscale_setting.this.id
}

output "name" {
  description = "Nombre de la configuración de autoscaling"
  value       = azurerm_monitor_autoscale_setting.this.name
}