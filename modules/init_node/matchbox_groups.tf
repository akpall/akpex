resource "matchbox_group" "flatcar-etcd-stage-0" {
  name    = "${var.node.name}-stage-0"
  profile = matchbox_profile.flatcar-etcd-stage-0.name
  selector = {
    mac = var.node.mac_address
  }
}

resource "matchbox_group" "flatcar-etcd-init-stage-1" {
  name    = "${var.node.name}-init-stage-1"
  profile = matchbox_profile.flatcar-etcd-init-stage-1.name
  selector = {
    mac        = var.node.mac_address
    os_install = true
  }
}
