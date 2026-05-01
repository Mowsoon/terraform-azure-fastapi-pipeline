output "acr_login_server" {
  description = "The FQDN of the Azure Container Registry"
  value       = azurerm_container_registry.main.login_server
}

output "key_vault_id" {
  description = "The Resource ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "container_app_fqdn" {
  description = "The public URL of the Container App"
  value       = azurerm_container_app.api.latest_revision_fqdn
}