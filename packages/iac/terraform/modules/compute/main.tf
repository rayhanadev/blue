resource "hcloud_server" "node" {
  name        = "blue-master-node"
  server_type = var.server_type
  location    = var.region
  image       = "ubuntu-22.04"
  ssh_keys    = [var.ssh_key]
}

terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "1.50.0"
    }
  }
}
