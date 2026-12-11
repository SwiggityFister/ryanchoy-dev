terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  # Start with local state. Once this works, move state to an Azure Storage
  # account (backend "azurerm") so it isn't only on your laptop.
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Reads the token from the CLOUDFLARE_API_TOKEN environment variable.
provider "cloudflare" {}

locals {
  www_domain = "www.${var.domain}"
  tags = {
    project = "portfolio"
    owner   = "ryan-choy"
    managed = "terraform"
  }
}

# ---------------------------------------------------------------------------
# Azure Static Web App (Free plan)
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "site" {
  name     = "rg-portfolio-${var.env}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_static_web_app" "site" {
  name                = "swa-ryanchoy-${var.env}"
  resource_group_name = azurerm_resource_group.site.name
  location            = var.location
  sku_tier            = "Free"
  sku_size            = "Free"
  tags                = local.tags
}

# ---------------------------------------------------------------------------
# www.ryanchoy.dev  (CNAME validation)
# The CNAME must exist before Azure tries to validate the domain.
# ---------------------------------------------------------------------------
resource "cloudflare_dns_record" "www" {
  zone_id = var.cloudflare_zone_id
  name    = local.www_domain
  type    = "CNAME"
  content = azurerm_static_web_app.site.default_host_name
  ttl     = 1     # 1 = automatic
  proxied = false # keep DNS-only so Azure can validate and issue the certificate
}

resource "azurerm_static_web_app_custom_domain" "www" {
  static_web_app_id = azurerm_static_web_app.site.id
  domain_name       = local.www_domain
  validation_type   = "cname-delegation"

  depends_on = [cloudflare_dns_record.www]
}

# ---------------------------------------------------------------------------
# ryanchoy.dev  (apex, TXT validation)
# Cloudflare flattens a CNAME at the apex, so it can point straight at Azure.
# ---------------------------------------------------------------------------
resource "azurerm_static_web_app_custom_domain" "apex" {
  static_web_app_id = azurerm_static_web_app.site.id
  domain_name       = var.domain
  validation_type   = "dns-txt-token"
}

resource "cloudflare_dns_record" "apex_validation" {
  zone_id = var.cloudflare_zone_id
  name    = "_dnsauth.${var.domain}"
  type    = "TXT"
  content = azurerm_static_web_app_custom_domain.apex.validation_token
  ttl     = 1

  # Azure clears the token once the domain is validated; don't let that
  # trigger a change on every later plan.
  lifecycle {
    ignore_changes = [content]
  }
}

resource "cloudflare_dns_record" "apex" {
  zone_id = var.cloudflare_zone_id
  name    = var.domain
  type    = "CNAME"
  content = azurerm_static_web_app.site.default_host_name
  ttl     = 1
  proxied = false
}
