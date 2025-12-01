resource "azurerm_linux_web_app" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.app_service_plan_id

  site_config {
    always_on = true

    application_stack {
      docker_image_name        = var.docker_image
      docker_registry_url      = var.docker_registry_url
      docker_registry_username = var.docker_registry_username
      docker_registry_password = var.docker_registry_password
    }

    # CORS configuration (permite el frontend)
    cors {
      allowed_origins = var.cors_allowed_origins
    }
  }

  app_settings = var.app_settings

  https_only = true

  tags = var.tags
}