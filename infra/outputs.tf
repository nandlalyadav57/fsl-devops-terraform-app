output "cdn_url" {
  description = "Public CDN URL"
  value       = "https://${azurerm_cdn_endpoint.endpoint.fqdn}"
}
