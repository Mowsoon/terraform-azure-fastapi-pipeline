output "acr_id" {
  value = azurerm_container_registry.main.id
  description = "The ID of the Azure Container Registry."
}

output "login_server" {
  value       = azurerm_container_registry.main.login_server
  description = "The login server FQDN of the Azure Container Registry"
}