output "server_ip" {
  description = "Public IP of the Hetzner server"
  value       = hcloud_server.node.ipv4_address
}
