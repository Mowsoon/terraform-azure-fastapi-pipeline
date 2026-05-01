variable "kv_id" {
  type        = string
  description = "The ID of the Key Vault"
}

variable "acr_id" {
  type        = string
  description = "The ID of the Azure Container Registry"
}

variable "container_app_id" {
  type        = string
  description = "The Principal ID of the Container App Managed Identity"
}