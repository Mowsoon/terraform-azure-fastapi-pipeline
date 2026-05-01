module "log_analytics" {
  source = "../../modules/log_analytics"
  project_name = var.project_name
  location = var.location
  resource_group_name = var.resource_group_name
}

module "acr" {
  source = "../../modules/acr"
  project_name = var.project_name
  location = var.location
  resource_group_name = var.resource_group_name
}

module "keyvault" {
  source = "../../modules/keyvault"
  project_name = var.project_name
  location = var.location
  resource_group_name = var.resource_group_name
}


module "containerapp" {
  source = "../../modules/containerapp"
  project_name = var.project_name
  location = var.location
  resource_group_name = var.resource_group_name
  container_cpu = var.container_cpu
  container_memory = var.container_memory

  log_analytics_workspace_id = module.log_analytics.log_analytics_workspace_id
  acr_login_server = module.acr.login_server
  key_vault_uri = module.keyvault.kv_uri

  custom_env_vars = {
    "EXTERNAL_API_URL" = "https://api.example.com"
    "ENVIRONMENT" = "prod"
    "LOG_LEVEL" = "INFO"
  }
}


module "rbac" {
  source = "../../modules/rbac"

  kv_id = module.keyvault.kv_id
  acr_id = module.acr.acr_id
  container_app_id = module.containerapp.container_app_id
}