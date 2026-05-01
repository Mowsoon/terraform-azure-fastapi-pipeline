module "name_infrastructure" {
  source              = "../../modules/module_name"
  project_name        = var.project_name
  location            = var.location
  resource_group_name = var.resource_group_name

  container_cpu    = var.container_cpu
  container_memory = var.container_memory


  custom_env_vars = {
    "LOG_LEVEL"   = "INFO"
    "ENVIRONMENT" = "PRODUCTION"
  }
}


