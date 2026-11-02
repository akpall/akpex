output "client_certificate_pem" {
  value = tls_locally_signed_cert.client.cert_pem
}

output "client_certificate_key" {
  value     = tls_private_key.client.private_key_pem
  sensitive = true
}

output "http_endpoint" {
  value = local.http_endpoint
}

output "rpc_endpoint" {
  value = local.rpc_endpoint
}
