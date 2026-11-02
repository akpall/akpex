data "ignition_config" "etcd_stage_1_base_config" {
  systemd = [
    data.ignition_systemd_unit.locksmithd_service.rendered,
    data.ignition_systemd_unit.systemd-sysupdate_service.rendered,
    data.ignition_systemd_unit.systemd-sysupdate_timer.rendered,
  ]
  files = [
    data.ignition_file.etc_kubernetes_pki_ca_crt.rendered,
    data.ignition_file.etc_kubernetes_pki_ca_key.rendered,
    data.ignition_file.etc_sysupdate_cilium_d_cilium_conf.rendered,
    data.ignition_file.etc_sysupdate_d_noop_conf.rendered,
    data.ignition_file.etc_sysupdate_keepalived_d_keepalived_conf.rendered,
    data.ignition_file.etc_sysupdate_kubernetes_d_kubernetes_conf.rendered,
    data.ignition_file.opt_extensions_cilium_cilium_raw.rendered,
    data.ignition_file.opt_extensions_keepalived_keepalived_raw.rendered,
    data.ignition_file.opt_extensions_kubernetes_kubernetes_raw.rendered,
    data.ignition_file.opt_extensions_haproxy_haproxy_raw.rendered,
    data.ignition_file.etc_sysupdate_haproxy_d_haproxy_conf.rendered,
  ]
  links = [
    data.ignition_link.etc_extensions_cilium_raw.rendered,
    data.ignition_link.etc_extensions_keepalived_raw.rendered,
    data.ignition_link.etc_extensions_kubernetes_raw.rendered,
    data.ignition_link.etc_extensions_haproxy_raw.rendered,
  ]
  merge {
    source = "data:text/plain;base64,${base64encode(data.ignition_config.base_config.rendered)}"
  }
}

data "ignition_file" "etc_sysupdate_cilium_d_cilium_conf" {
  path = "/etc/sysupdate.cilium.d/cilium.conf"
  source {
    source = "https://extensions.flatcar.org/extensions/cilium.conf"
  }
}

data "ignition_file" "etc_sysupdate_d_noop_conf" {
  path = "/etc/sysupdate.d/noop.conf"
  source {
    source = "https://extensions.flatcar.org/extensions/noop.conf"
  }
}

data "ignition_file" "etc_sysupdate_keepalived_d_keepalived_conf" {
  path = "/etc/sysupdate.keepalived.d/keepalived.conf"
  source {
    source = "https://extensions.flatcar.org/extensions/keepalived.conf"
  }
}

data "ignition_file" "etc_sysupdate_haproxy_d_haproxy_conf" {
  path = "/etc/sysupdate.haproxy.d/haproxy.conf"
  source {
    source = "https://extensions.flatcar.org/extensions/haproxy.conf"
  }
}

data "ignition_file" "etc_sysupdate_kubernetes_d_kubernetes_conf" {
  path = "/etc/sysupdate.kubernetes.d/kubernetes-v${var.kubernetes_config_version}.conf"
  source {
    source = "https://extensions.flatcar.org/extensions/kubernetes/kubernetes-v${var.kubernetes_config_version}.conf"
  }
}

data "ignition_file" "opt_extensions_cilium_cilium_raw" {
  path = "/opt/extensions/cilium/cilium-v${var.cilium_version}-x86-64.raw"
  source {
    source = "https://extensions.flatcar.org/extensions/cilium-v${var.cilium_version}-x86-64.raw"
  }
}

data "ignition_file" "opt_extensions_keepalived_keepalived_raw" {
  path = "/opt/extensions/keepalived/keepalived-v${var.keepalived_version}-x86-64.raw"
  source {
    source = "https://extensions.flatcar.org/extensions/keepalived-v${var.keepalived_version}-x86-64.raw"
  }
}

data "ignition_file" "opt_extensions_haproxy_haproxy_raw" {
  path = "/opt/extensions/haproxy/haproxy-${var.haproxy_version}-x86-64.raw"
  source {
    source = "https://extensions.flatcar.org/extensions/haproxy-${var.haproxy_version}-x86-64.raw"
  }
}

data "ignition_file" "opt_extensions_kubernetes_kubernetes_raw" {
  path = "/opt/extensions/kubernetes/kubernetes-v${var.kubernetes_version}-x86-64.raw"
  source {
    source = "https://extensions.flatcar.org/extensions/kubernetes-v${var.kubernetes_version}-x86-64.raw"
  }
}

data "ignition_link" "etc_extensions_cilium_raw" {
  path   = "/etc/extensions/cilium.raw"
  target = "/opt/extensions/cilium/cilium-v${var.cilium_version}-x86-64.raw"
}

data "ignition_link" "etc_extensions_keepalived_raw" {
  path   = "/etc/extensions/keepalived.raw"
  target = "/opt/extensions/keepalived/keepalived-v${var.keepalived_version}-x86-64.raw"
}

data "ignition_link" "etc_extensions_haproxy_raw" {
  path   = "/etc/extensions/haproxy.raw"
  target = "/opt/extensions/haproxy/haproxy-${var.haproxy_version}-x86-64.raw"
}

data "ignition_link" "etc_extensions_kubernetes_raw" {
  path   = "/etc/extensions/kubernetes.raw"
  target = "/opt/extensions/kubernetes/kubernetes-v${var.kubernetes_version}-x86-64.raw"
}

data "ignition_systemd_unit" "locksmithd_service" {
  name = "locksmithd.service"
  mask = true
}

data "ignition_systemd_unit" "systemd-sysupdate_service" {
  name    = "systemd-sysupdate.service"
  enabled = true
  dropin {
    name    = "kubernetes.conf"
    content = <<-EOF
      [Service]
      ExecStartPre=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/kubernetes.raw > /tmp/kubernetes"
      ExecStartPre=/usr/lib/systemd/systemd-sysupdate -C kubernetes update
      ExecStartPost=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/kubernetes.raw > /tmp/kubernetes-new"
      ExecStartPost=/usr/bin/sh -c "if ! cmp --silent /tmp/kubernetes /tmp/kubernetes-new; then touch /run/reboot-required; fi"
    EOF
  }
  dropin {
    name    = "cilium.conf"
    content = <<-EOF
      [Service]
      ExecStartPre=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/cilium.raw > /tmp/cilium"
      ExecStartPre=/usr/lib/systemd/systemd-sysupdate -C cilium update
      ExecStartPost=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/cilium.raw > /tmp/cilium-new"
      ExecStartPost=/usr/bin/sh -c "if ! cmp --silent /tmp/cilium /tmp/cilium-new; then touch /run/reboot-required; fi"
    EOF
  }
  dropin {
    name    = "keepalived.conf"
    content = <<-EOF
      [Service]
      ExecStartPre=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/keepalived.raw > /tmp/keepalived"
      ExecStartPre=/usr/lib/systemd/systemd-sysupdate -C keepalived update
      ExecStartPost=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/keepalived.raw > /tmp/keepalived-new"
      ExecStartPost=/usr/bin/sh -c "if ! cmp --silent /tmp/keepalived /tmp/keepalived-new; then touch /run/reboot-required; fi"
    EOF
  }
  dropin {
    name    = "haproxy.conf"
    content = <<-EOF
      [Service]
      ExecStartPre=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/haproxy.raw > /run/haproxy-sysext"
      ExecStartPre=/usr/lib/systemd/systemd-sysupdate -C haproxy update
      ExecStartPost=/usr/bin/sh -c "readlink --canonicalize /etc/extensions/haproxy.raw > /run/haproxy-sysext-new"
      ExecStartPost=/usr/bin/sh -c "if ! cmp --silent /run/haproxy-sysext /run/haproxy-sysext-new; then touch /run/reboot-required; fi"
    EOF
  }
}

data "ignition_systemd_unit" "systemd-sysupdate_timer" {
  name    = "systemd-sysupdate.timer"
  enabled = true
}

data "ignition_file" "etc_kubernetes_pki_ca_crt" {
  path = "/etc/kubernetes/pki/ca.crt"
  content {
    content = var.kubernetes_ca_crt
  }
  mode = 420
}

data "ignition_file" "etc_kubernetes_pki_ca_key" {
  path = "/etc/kubernetes/pki/ca.key"
  content {
    content = var.kubernetes_ca_key
  }
  mode = 384
}
