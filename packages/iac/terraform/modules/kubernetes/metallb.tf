resource "null_resource" "install_metallb" {
  depends_on = [null_resource.install_helm]

  provisioner "remote-exec" {
    inline = [
      "helm repo add metallb https://metallb.github.io/metallb",
      "helm repo update",
      "kubectl create namespace metallb-system || true",
      "helm install metallb metallb/metallb --namespace metallb-system",
      "k3s kubectl wait --for=condition=Ready pod --namespace metallb-system --all --timeout=60s"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}

resource "null_resource" "update_metallb_ip_pool" {
  depends_on = [
    null_resource.copy_manifests,
    null_resource.install_metallb
  ]

  provisioner "remote-exec" {
    inline = [
      "bash -c 'echo \"Waiting for MetalLB webhook to be ready...\"; until kubectl get endpoints -n metallb-system metallb-webhook-service -o jsonpath=\"{.subsets[0].addresses[0].ip}\" | grep -q .; do echo \"Still waiting...\"; sleep 5; done'",
      "kubectl apply -f /tmp/manifests/metallb-ip-pool.yaml"
    ]
  }

  connection {
    type        = local.ssh.type
    user        = local.ssh.user
    private_key = local.ssh.private_key
    host        = local.ssh.host
  }
}
