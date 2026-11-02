data "ignition_config" "etcd_stage_0_installer" {
  systemd = [
    data.ignition_systemd_unit.installer.rendered
  ]
  files = [
    data.ignition_file.opt_installer.rendered
  ]
  merge {
    source = "data:text/plain;base64,${base64encode(data.ignition_config.base_config.rendered)}"
  }
}

data "ignition_systemd_unit" "installer" {
  name    = "installer.service"
  content = <<-EOF
    [Unit]
    Requires=network-online.target
    After=network-online.target
    [Service]
    Type=simple
    ExecStart=/opt/installer
    [Install]
    WantedBy=multi-user.target
  EOF
}

data "ignition_file" "opt_installer" {
  path = "/opt/installer"
  mode = 320
  content {
    content = <<-EOF
      #!/bin/bash -ex
      curl --retry 10 '${var.matchbox_http_endpoint}/ignition?mac=${var.node.mac_address}&os_install=true' -o ignition.json
      flatcar-install \
        -d /dev/vda \
        -b ${var.matchbox_http_endpoint}/assets/flatcar \
        -i ignition.json
      udevadm settle
      systemctl reboot
    EOF
  }
}
