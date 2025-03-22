resource "cloudflare_dns_record" "wildcard" {
  name    = "*.${var.domain}"
  ttl     = 300
  type    = "A"
  zone_id = var.cloudflare_zone_id
  content = var.server_ip
  proxied = false
}

terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.1.0"
    }
  }
}
