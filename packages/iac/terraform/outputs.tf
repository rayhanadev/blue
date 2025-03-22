output "server_ip" {
  description = "Public IP address of the Hetzner server"
  value       = module.compute.server_ip
}
