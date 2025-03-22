resource "null_resource" "install_cert_manager" {
  depends_on = [null_resource.install_helm]

  provisioner "remote-exec" {
    inline = [
      "helm repo add jetstack https://charts.jetstack.io",
      "helm repo update",
      "kubectl create namespace cert-manager || true",
      "helm install cert-manager jetstack/cert-manager --namespace cert-manager --set crds.enabled=true",
      "k3s kubectl wait --for=condition=Ready pod -l app.kubernetes.io/instance=cert-manager --namespace cert-manager --timeout=60s"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "cloudflare_secret" {
  depends_on = [
    null_resource.copy_manifests,
    null_resource.install_cert_manager
  ]

  provisioner "remote-exec" {
    inline = [
      "kubectl apply -f /tmp/manifests/cloudflare-secret.yaml",
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "letsencrypt_wildcard_issuer" {
  depends_on = [
    null_resource.copy_manifests,
    null_resource.cloudflare_secret
  ]

  provisioner "remote-exec" {
    inline = [
      "kubectl apply -f /tmp/manifests/letsencrypt-wildcard-issuer.yaml",
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "wildcard_certificate" {
  depends_on = [
    null_resource.copy_manifests,
    null_resource.letsencrypt_wildcard_issuer
  ]

  provisioner "remote-exec" {
    inline = [
      "kubectl apply -f /tmp/manifests/wildcard-certificate.yaml",
      "k3s kubectl wait --for=condition=Ready certificate/wildcard-cert --namespace default --timeout=100s"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "wildcard_ingress" {
  depends_on = [
    null_resource.copy_manifests,
    null_resource.default_backend,
    null_resource.wildcard_certificate
  ]

  provisioner "remote-exec" {
    inline = [
      "kubectl apply -f /tmp/manifests/wildcard-ingress.yaml",
      "k3s kubectl wait --namespace kube-system --for=condition=Ready pod --selector=app.kubernetes.io/name=ingress-nginx --timeout=60s"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}
