resource "matchbox_group" "worker" {
  name    = "${var.node.name}-worker"
  profile = matchbox_profile.worker.name
  selector = {
    mac = var.node.mac_address
  }
}
