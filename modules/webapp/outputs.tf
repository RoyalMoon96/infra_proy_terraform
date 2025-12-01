output "id" {
  description = "ID de la Web App"
  value       = azurerm_linux_web_app.this.id
}

output "name" {
  description = "Nombre de la Web App"
  value       = azurerm_linux_web_app.this.name
}

output "default_hostname" {
  description = "Hostname por defecto de la Web App"
  value       = azurerm_linux_web_app.this.default_hostname
}

output "outbound_ip_addresses" {
  description = "IPs de salida de la Web App"
  value       = azurerm_linux_web_app.this.outbound_ip_addresses
}