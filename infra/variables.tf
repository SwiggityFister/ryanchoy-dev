variable "subscription_id" {
  description = "Azure subscription ID to deploy into."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for ryanchoy.dev (Cloudflare dashboard > domain > Overview, right-hand side)."
  type        = string
}

variable "domain" {
  description = "Apex domain for the site."
  type        = string
  default     = "ryanchoy.dev"
}

variable "env" {
  description = "Environment name used in resource names."
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for the Static Web App resource. Content is served globally either way; East Asia (Hong Kong) is the closest region that offers Static Web Apps."
  type        = string
  default     = "eastasia"
}
