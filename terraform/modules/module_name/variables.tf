variable "resource_group_name" {
  description = "The name of the Resource Group host"
  type        = string
  default     = "rg-myproject-prod"
}

variable "location" {
  description = "The Azure region to deploy resources in"
  type        = string
  default     = "location"
}

variable "project_name" {
  description = "Project prefix for resources naming"
  type        = string
  default     = "name"
}

variable "container_cpu" {
  type        = number
  description = "CPU allocation for the container"
}

variable "container_memory" {
  type        = string
  description = "Memory allocation for the container"
}


variable "custom_env_vars" {
  type        = map(string)
  description = "Map of custom environment variables"
  default     = {}
}