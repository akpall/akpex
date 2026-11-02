locals {
  haproxy_cfg_backend = join("\n", [
    for k, v in var.nodes :
    "server ${k} ${var.node_ips["${k}"]}:6443 check verify none"
    if contains(["init", "join"], try(v.role, ""))
  ])
  replace_triggers = [
    data.ignition_config.etcd_stage_1_ha_worker.rendered,
    var.cilium_version,
    var.dns_servers,
    var.gateway,
    var.flatcar_initrd,
    var.flatcar_kernel,
    var.flatcar_network_cidr,
    var.haproxy_version,
    var.ip_address,
    var.keepalived_password,
    var.keepalived_version,
    var.kubernetes_ca_crt,
    var.kubernetes_ca_crt_hash,
    var.kubernetes_ca_key,
    var.kubernetes_certificate_key,
    var.kubernetes_config_version,
    var.kubernetes_ha_ip,
    var.kubernetes_token,
    var.kubernetes_version,
    var.matchbox_ca_crt,
    var.matchbox_client_crt,
    var.matchbox_client_key,
    var.matchbox_http_endpoint,
    var.matchbox_rpc_endpoint,
    var.network_name,
    var.node,
    var.node_ips,
    var.nodes,
  ]
}
