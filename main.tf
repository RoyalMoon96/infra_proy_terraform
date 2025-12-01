# Resource Group
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# App Service Plan con soporte para Docker y Autoscaling
module "app_service_plan" {
  source = "./modules/app-service-plan"

  name                = "${var.project_name}-asp"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku_name            = var.app_service_plan_sku
  tags                = var.tags
}

# Backend Web App
module "backend_webapp" {
  source = "./modules/webapp"

  name                = "${var.project_name}-backend"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  app_service_plan_id = module.app_service_plan.id

  docker_image                  = var.backend_image
  docker_registry_url           = var.docker_registry_url
  docker_registry_username      = var.docker_registry_username
  docker_registry_password      = var.docker_registry_password
  
  app_settings = merge(
    var.backend_env_vars,
    {
      FRONTEND_URL                      = "https://${var.project_name}-frontend.azurewebsites.net"
      WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
      DOCKER_ENABLE_CI                  = "true"
    }
  )

  tags = var.tags
}

# Frontend Web App
module "frontend_webapp" {
  source = "./modules/webapp"

  name                = "${var.project_name}-frontend"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  app_service_plan_id = module.app_service_plan.id

  docker_image                  = var.frontend_image
  docker_registry_url           = var.docker_registry_url
  docker_registry_username      = var.docker_registry_username
  docker_registry_password      = var.docker_registry_password
  
  app_settings = {
    BACKEND_URL                         = "https://${var.project_name}-backend.azurewebsites.net"
    ENV                                 = "production"
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
    DOCKER_ENABLE_CI                    = "true"
  }

  tags = var.tags
}

# Autoscaling para Backend
module "backend_autoscale" {
  source = "./modules/autoscale"

  name                = "${var.project_name}-backend-autoscale"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  target_resource_id  = module.app_service_plan.id

  min_instances                  = var.autoscale_min_instances
  max_instances                  = var.autoscale_max_instances
  cpu_threshold_scale_out        = var.autoscale_cpu_threshold_scale_out
  cpu_threshold_scale_in         = var.autoscale_cpu_threshold_scale_in

  tags = var.tags
}