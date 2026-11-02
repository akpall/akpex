resource "tls_private_key" "server" {
  algorithm   = var.algorithm
  rsa_bits    = var.algorithm == "RSA" ? var.rsa_bits : null
  ecdsa_curve = var.algorithm == "ECDSA" ? var.ecdsa_curve : null
}

resource "tls_cert_request" "server" {
  private_key_pem = tls_private_key.server.private_key_pem

  subject {
    common_name = var.node.name
  }

  dns_names    = [var.node.name]
  ip_addresses = [var.ip_address]
}

resource "tls_locally_signed_cert" "server" {
  cert_request_pem   = tls_cert_request.server.cert_request_pem
  ca_private_key_pem = var.ca_key_pem
  ca_cert_pem        = var.ca_cert_pem

  validity_period_hours = 8760

  allowed_uses = [
    "digital_signature",
    "content_commitment",
    "key_encipherment",
    "server_auth"
  ]
}
