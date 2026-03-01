terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = "${var.prefix}-rg"
  location = var.location
  tags     = var.tags
}

# ─── Storage Account (static website hosting) ─────────────────────────────────
resource "azurerm_storage_account" "main" {
  name                     = "${replace(var.prefix, "-", "")}sa"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  static_website {
    index_document     = "index.html"
    error_404_document = "404.html"
  }

  blob_properties {
    cors_rule {
      allowed_origins    = ["*"]
      allowed_methods    = ["GET", "HEAD"]
      allowed_headers    = ["*"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 3600
    }
  }

  tags = var.tags
}

# ─── CDN Profile ───────────────────────────────────────────────────────────────
resource "azurerm_cdn_profile" "main" {
  name                = "${var.prefix}-cdn"
  location            = "global"
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "Standard_Microsoft"
  tags                = var.tags
}

# ─── CDN Endpoint ─────────────────────────────────────────────────────────────
resource "azurerm_cdn_endpoint" "main" {
  name                = "${var.prefix}-endpoint"
  profile_name        = azurerm_cdn_profile.main.name
  location            = "global"
  resource_group_name = azurerm_resource_group.main.name
  origin_host_header  = azurerm_storage_account.main.primary_web_host

  origin {
    name      = "static-website"
    host_name = azurerm_storage_account.main.primary_web_host
  }

  delivery_rule {
    name  = "EnforceHTTPS"
    order = 1

    request_scheme_condition {
      operator     = "Equal"
      match_values = ["HTTP"]
    }

    url_redirect_action {
      redirect_type = "Found"
      protocol      = "Https"
    }
  }

  delivery_rule {
    name  = "CachingRule"
    order = 2

    request_uri_condition {
      operator     = "BeginsWith"
      match_values = ["/"]
    }

    cache_expiration_action {
      behavior = "SetIfMissing"
      duration = "7.00:00:00"
    }
  }

  tags = var.tags
}
