module "compute" {
  source      = "./modules/compute"
  server_type = var.server_type
  region      = var.region
  ssh_key     = var.ssh_key

  providers = {
    hcloud = hcloud
  }
}

module "kubernetes" {
  source               = "./modules/kubernetes"
  email                = var.email
  domain               = var.domain
  server_ip            = module.compute.server_ip
  ssh_private_key_path = var.ssh_private_key_path
  cloudflare_api_token = var.cloudflare_api_token
}

module "dns" {
  source             = "./modules/dns"
  cloudflare_zone_id = var.cloudflare_zone_id
  domain             = var.domain
  server_ip          = module.compute.server_ip

  providers = {
    cloudflare = cloudflare
  }
}
