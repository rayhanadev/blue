variable "domain" {
  description = "Domain name for DNS record"
  type        = string
}

variable "email" {
  description = "Email to use for LetsEncrypt certificate"
  type        = string
}

variable "cloudflare_api_token" {
  description = "Cloudflare API Token"
  type        = string
}

variable "server_ip" {
  description = "IP address of the K3s master node"
  type        = string
}

variable "ssh_private_key_path" {
  description = "SSH private key for server access"
  type        = string
}
