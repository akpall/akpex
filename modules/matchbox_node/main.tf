resource "tls_private_key" "ssh" {
  algorithm   = var.algorithm
  rsa_bits    = var.algorithm == "RSA" ? var.rsa_bits : null
  ecdsa_curve = var.algorithm == "ECDSA" ? var.ecdsa_curve : null
}

resource "local_sensitive_file" "ssh_private_key" {
  filename        = abspath("${path.module}/.ssh/${var.node.name}.key")
  content         = tls_private_key.ssh.private_key_pem
  file_permission = "0600"
}
