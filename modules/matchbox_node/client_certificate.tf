resource "tls_private_key" "client" {
  algorithm   = var.algorithm
  rsa_bits    = var.algorithm == "RSA" ? var.rsa_bits : null
  ecdsa_curve = var.algorithm == "ECDSA" ? var.ecdsa_curve : null
}

resource "tls_cert_request" "client" {
  private_key_pem = tls_private_key.client.private_key_pem

  subject {
    common_name = var.node.name
  }

  dns_names    = []
  ip_addresses = []
}

resource "tls_locally_signed_cert" "client" {
  cert_request_pem   = tls_cert_request.client.cert_request_pem
  ca_private_key_pem = var.ca_key_pem
  ca_cert_pem        = var.ca_cert_pem

  validity_period_hours = 8760

  allowed_uses = [
    "digital_signature",
    "content_commitment",
    "key_encipherment",
    "client_auth"
  ]
}
