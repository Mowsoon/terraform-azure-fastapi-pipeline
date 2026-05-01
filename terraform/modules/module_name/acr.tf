# Azure Container Registry (ACR) resource definition
resource "azurerm_container_registry" "main" {
  name                = "acr${var.project_name}prod"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = false
}