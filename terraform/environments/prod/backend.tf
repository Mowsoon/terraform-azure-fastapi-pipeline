terraform {
  backend "azurerm" {
    resource_group_name  = "rg-myproject-prod"
    storage_account_name = "sttfstatemyproject"
    container_name       = "tfstate"
    key                  = "name-api.tfstate"
  }
}
