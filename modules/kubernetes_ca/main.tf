resource "tls_private_key" "key" {
  algorithm   = var.algorithm
  rsa_bits    = var.algorithm == "RSA" ? var.rsa_bits : null
  ecdsa_curve = var.algorithm == "ECDSA" ? var.ecdsa_curve : null
}

resource "tls_self_signed_cert" "crt" {
  private_key_pem = tls_private_key.key.private_key_pem

  subject {
    common_name = var.common_name
  }

  validity_period_hours = var.validity_period_hours

  is_ca_certificate = true

  allowed_uses = var.allowed_uses
}

data "external" "ca_cert_hash" {
  program = ["bash", "-c", <<-EOT
    set -euo pipefail
    cert=$(jq -r '.cert')
    hash=$(printf '%s' "$cert" \
      | openssl x509 -pubkey -noout \
      | openssl pkey -pubin -outform der 2>/dev/null \
      | openssl dgst -sha256 -hex \
      | awk '{print $2}')
    printf '{"hash":"%s"}' "$hash"
  EOT
  ]

  query = {
    cert = tls_self_signed_cert.crt.cert_pem
  }
}
