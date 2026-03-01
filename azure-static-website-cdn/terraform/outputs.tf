output "storage_account_name" {
  value = azurerm_storage_account.main.name
}

output "static_website_url" {
  value = azurerm_storage_account.main.primary_web_endpoint
}

output "cdn_endpoint_url" {
  value = "https://${azurerm_cdn_endpoint.main.host_name}"
}

output "cdn_endpoint_name" {
  value = azurerm_cdn_endpoint.main.name
}

output "cdn_profile_name" {
  value = azurerm_cdn_profile.main.name
}
