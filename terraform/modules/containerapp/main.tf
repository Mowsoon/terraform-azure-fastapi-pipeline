resource "azurerm_container_app_environment" "main" {
  name                       = "cae-${var.project_name}-prod"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  log_analytics_workspace_id = var.log_analytics_workspace_id
}

resource "azurerm_container_app" "api" {
  name                         = "ca-${var.project_name}-api-prod"
  resource_group_name          = var.resource_group_name
  container_app_environment_id = azurerm_container_app_environment.main.id
  revision_mode                = "Single"

  identity {
    type = "SystemAssigned"
  }


  registry {
    server   = var.acr_login_server
    identity = "System"
  }

  secret {
    name                = "external-api-key-ref"
    key_vault_secret_id = "${var.key_vault_uri}secrets/EXTERNAL-API-KEY"
    identity            = "System"
  }

  secret {
    name                = "external-api-token-ref"
    key_vault_secret_id = "${var.key_vault_uri}secrets/EXTERNAL-API-TOKEN"
    identity            = "System"
  }

  template {
    container {
      name = "api-container"
      image  = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
      cpu    = var.container_cpu
      memory = var.container_memory


      dynamic "env" {
        for_each = var.custom_env_vars
        content {
          name  = env.key
          value = env.value
        }

      }

      env {
        name =  "EXTERNAL_API_URL"
        value = "https://api.example.com"
      }

      env {
        name        = "EXTERNAL_API_KEY"
        secret_name = "external-api-key-ref"
      }

      env {
        name        = "EXTERNAL_API_TOKEN"
        secret_name = "external-api-token-ref"
      }


      liveness_probe {
        transport               = "HTTP"
        port                    = 8000
        path                    = "/api/health"
        initial_delay           = 15
        interval_seconds        = 10
        failure_count_threshold = 3
      }

      readiness_probe {
        transport               = "HTTP"
        port                    = 8000
        path                    = "/api/health"
        success_count_threshold = 1
      }


    }

    min_replicas = 1
    max_replicas = 3

    custom_scale_rule {
      name             = "http-concurrent-requests"
      custom_rule_type = "http"
      metadata = {
        concurrentRequests = "50"
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].container[0].image,
      secret
    ]
  }

  ingress {
    allow_insecure_connections = false
    external_enabled           = true
    target_port                = 8000

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}
