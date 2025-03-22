variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "domain" {
  description = "Domain name for DNS record"
  type        = string
}

variable "server_ip" {
  description = "IP address to associate with the DNS record"
  type        = string
}
