data "ignition_config" "base_config" {
  files = [
    data.ignition_file.etc_hostname.rendered
  ]
  users = [
    data.ignition_user.core.rendered
  ]
}

data "ignition_user" "core" {
  name                = "core"
  ssh_authorized_keys = var.node.ssh_authorized_keys
}

data "ignition_file" "etc_hostname" {
  path = "/etc/hostname"
  content {
    content = var.node.name
  }
}
