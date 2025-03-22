resource "null_resource" "install_nginx_ingress" {
  depends_on = [null_resource.install_helm]

  provisioner "remote-exec" {
    inline = [
      "helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx",
      "helm repo update",
      "helm install nginx-ingress ingress-nginx/ingress-nginx --namespace kube-system --set controller.service.type=LoadBalancer",
      "k3s kubectl wait --for=condition=Ready pod -l app.kubernetes.io/name=ingress-nginx --namespace kube-system --timeout=60s"
    ]
  }

  connection {
    type        = "ssh"
    user        = "root"
    private_key = file(var.ssh_private_key_path)
    host        = var.server_ip
  }
}

resource "null_resource" "default_backend" {
  depends_on = [
    null_resource.copy_manifests,
    null_resource.install_nginx_ingress,
    null_resource.wildcard_ingress,
  ]

  provisioner "remote-exec" {
    inline = [
      "kubectl apply -f /tmp/manifests/default-backend.yaml",
      "k3s kubectl wait --for=condition=Ready pod -l app=default-backend --namespace default --timeout=60s"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}
