resource "azurerm_monitor_autoscale_setting" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  target_resource_id  = var.target_resource_id

  profile {
    name = "default"

    capacity {
      default = var.default_instances
      minimum = var.min_instances
      maximum = var.max_instances
    }

    # Regla: Escalar hacia arriba cuando CPU > threshold
    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = var.target_resource_id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"  # Ventana de 5 minutos
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = var.cpu_threshold_scale_out
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"  # 5 minutos de cooldown
      }
    }

    # Regla: Escalar hacia abajo cuando CPU < threshold
    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = var.target_resource_id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = var.cpu_threshold_scale_in
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    # Regla adicional: Escalar por peticiones HTTP (muy sensible)
    rule {
      metric_trigger {
        metric_name        = "HttpQueueLength"
        metric_resource_id = var.target_resource_id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 10  # Si hay más de 10 peticiones en cola
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }

  notification {
    email {
      send_to_subscription_administrator    = false
      send_to_subscription_co_administrator = false
      custom_emails                         = var.notification_emails
    }
  }

  tags = var.tags
}