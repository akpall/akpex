locals {
  block      = "${var.network}/${var.cidr}"
  netmask    = cidrnetmask("${local.gateway}/${var.cidr}")
  gateway    = cidrhost(local.block, 1)
  dhcp_start = cidrhost(local.block, length(var.node_names) + 2)
  dhcp_end   = cidrhost(local.block, -2)
  node_ip = {
    for i, name in var.node_names :
    name => cidrhost(local.block, i + 2)
  }
}
