variable "project_name" {
  type = string
  default = "name"
  description = "Project name"
}

variable "location" {
  type = string
  default = "francecentral"
  description = "Azure region"
}

variable "resource_group_name" {
  type = string
  default = "rg-myproject-prod"
  description = "Resource group name"
}

variable "container_cpu" {
  type = number
  default = 0.5
  description = "Container CPU"
}

variable "container_memory" {
  type = string
  default = "1.0Gi"
  description = "Container memory"
}