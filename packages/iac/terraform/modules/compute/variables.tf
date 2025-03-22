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
