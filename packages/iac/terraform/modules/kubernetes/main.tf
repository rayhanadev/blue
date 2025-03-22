locals {
  ssh = {
    type        = "ssh"
    user        = "root"
    private_key = file(var.ssh_private_key_path)
    host        = var.server_ip
  }
  manifest_templates = fileset("${path.module}/manifests", "*.yaml")
}

resource "null_resource" "install_k3s" {
  provisioner "remote-exec" {
    inline = [
      "curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC='--disable traefik' sh -",
      "mkdir -p $HOME/.kube",
      "sudo cp /etc/rancher/k3s/k3s.yaml $HOME/.kube/config",
      "sudo chown $(id -u):$(id -g) $HOME/.kube/config",
      "sleep 10",
      "k3s kubectl wait --for=condition=Ready node --all --timeout=60s",
      "mkdir -p /tmp/manifests"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "install_helm" {
  depends_on = [null_resource.install_k3s]

  provisioner "remote-exec" {
    inline = [
      "curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3",
      "chmod 700 get_helm.sh",
      "./get_helm.sh",
      "rm -f get_helm.sh"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "copy_manifests" {
  depends_on = [null_resource.install_k3s]

  for_each = toset(local.manifest_templates)

  provisioner "file" {
    content = templatefile(
      "${path.module}/manifests/${each.value}",
      {
        cloudflare_api_token = base64encode(var.cloudflare_api_token),
        server_ip            = var.server_ip,
        email                = var.email,
        domain               = var.domain
      }
    )

    destination = "/tmp/manifests/${each.value}"
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "fetch_kubeconfig" {
  depends_on = [null_resource.install_k3s]

  provisioner "local-exec" {
    command = <<EOT
      mkdir -p ~/.kube
      scp -i ${var.ssh_private_key_path} -o StrictHostKeyChecking=no root@${var.server_ip}:/etc/rancher/k3s/k3s.yaml ~/.kube/config
      sed -i 's/127.0.0.1/${var.server_ip}/g' ~/.kube/config
      chmod 600 ~/.kube/config
    EOT
  }
}
