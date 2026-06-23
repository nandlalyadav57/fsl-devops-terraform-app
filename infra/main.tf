provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "rg" {
  name     = "fsl-${var.environment}-rg"
  location = "eastus"
}

resource "azurerm_storage_account" "sa" {
  name                     = "fsl${var.environment}sa"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  static_website {
    index_document = "index.html"
  }
}

resource "azurerm_storage_container" "app" {
  name                  = "app"
  storage_account_name  = azurerm_storage_account.sa.name
  container_access_type = "blob"
}

resource "azurerm_cdn_profile" "cdn" {
  name                = "fsl-${var.environment}-cdnprofile"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Standard_Microsoft"
}

resource "azurerm_cdn_endpoint" "endpoint" {
  name                = "fsl-${var.environment}-endpoint"
  profile_name        = azurerm_cdn_profile.cdn.name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  is_http_allowed     = true

  origin {
    name = "blobOrigin"

    # Extract only hostname from the URL
    host_name = replace(azurerm_storage_account.sa.primary_web_endpoint, "https://", "")
  }
}

resource "azurerm_log_analytics_workspace" "law" {
  name                = "fsl-${var.environment}-logs"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
}
