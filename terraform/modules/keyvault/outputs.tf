output "kv_id" {
  value = azurerm_key_vault.main.id
  sensitive = true
  description = "Key Vault ID"
}

output "kv_uri" {
  value       = azurerm_key_vault.main.vault_uri
  description = "The URI of the Key Vault"
}