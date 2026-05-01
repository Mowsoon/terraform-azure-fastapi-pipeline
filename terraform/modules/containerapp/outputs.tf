output "container_app_id" {
  value = azurerm_container_app.api.identity[0].principal_id
  description = "The principal ID of the managed identity assigned to the container app."
}