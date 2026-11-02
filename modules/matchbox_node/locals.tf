locals {
  replace_triggers = [
    var.node,
    var.dns_servers,
    var.cidr,
    var.ip_address,
    var.gateway,
    var.algorithm,
    var.ecdsa_curve,
    var.rsa_bits,
    var.ca_cert_pem,
    var.ca_key_pem,
    var.matchbox_assets_path,
    var.image,
    data.ignition_config.flatcar-matchbox.rendered,
  ]
  http_endpoint = "http://${var.ip_address}:8080"
  rpc_endpoint  = "${var.ip_address}:8081"
}
