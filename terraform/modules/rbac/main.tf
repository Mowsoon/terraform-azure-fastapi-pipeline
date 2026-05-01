# Role assignment for the Container App's managed identity to access Key Vault secrets
resource "azurerm_role_assignment" "kv_secret_user" {
  scope                = var.kv_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.container_app_id
}

# Role assignment for the Container App's managed identity to pull images from ACR
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = var.container_app_id
}