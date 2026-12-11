output "default_host_name" {
  description = "Azure-generated hostname; the site is reachable here before DNS is set up."
  value       = azurerm_static_web_app.site.default_host_name
}

output "deployment_token" {
  description = "Token for GitHub Actions. Store it as the AZURE_STATIC_WEB_APPS_API_TOKEN repo secret."
  value       = azurerm_static_web_app.site.api_key
  sensitive   = true
}

output "site_urls" {
  value = ["https://${var.domain}", "https://www.${var.domain}"]
}
