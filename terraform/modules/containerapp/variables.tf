variable "project_name" {
  type = string
  description = "The name of the project"
}

variable "location" {
  type = string
  description = "The Azure region where the resource will be deployed"
}

variable "resource_group_name" {
    type = string
    description = "The name of the resource group"
}

variable "container_cpu" {
  type = number
  description = "The number of CPU cores to allocate to the container"
  default = 0.5
}


variable "container_memory" {
  type = string
  description = "The amount of memory to allocate to the container"
  default = "1.0Gi"
}

variable "custom_env_vars" {
  type = map(string)
  description = "A map of custom environment variables to pass to the container"
  default = {}
}


variable "log_analytics_workspace_id" {
  type        = string
  description = "The ID of the Log Analytics Workspace"
}

variable "acr_login_server" {
  type        = string
  description = "The login server URL of the ACR"
}

variable "key_vault_uri" {
  type        = string
  description = "The URI of the Key Vault"
}

