variable "hcloud_token" {
  description = "Hetzner Cloud API Token"
  type        = string
  sensitive   = true
}

variable "cloudflare_api_token" {
  description = "Cloudflare API Token"
  type        = string
  sensitive   = true
}

variable "ssh_private_key_path" {
  description = "Path to SSH private key for server access"
  type        = string
  sensitive   = true
}

variable "server_type" {
  description = "Hetzner server type"
  type        = string
  default     = "cpx21"
}

variable "region" {
  description = "Hetzner region"
  type        = string
  default     = "fsn1"
}

variable "ssh_key" {
  description = "SSH key for server access"
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "email" {
  description = "Email for LetsEncrypt certificate"
  type        = string
}

variable "domain" {
  description = "Domain name for Cloudflare DNS"
  type        = string
}
