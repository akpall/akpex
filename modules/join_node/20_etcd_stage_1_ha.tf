data "ignition_config" "etcd_stage_1_ha" {
  systemd = [
    data.ignition_systemd_unit.haproxy_service.rendered,
    data.ignition_systemd_unit.keepalived_service.rendered,
  ]
  files = [
    data.ignition_file.etc_haproxy_haproxy_cfg.rendered,
    data.ignition_file.etc_keepalived_check_apiserver_sh.rendered,
    data.ignition_file.etc_sysctl_d_99-haproxy_conf.rendered,
  ]
  directories = [
    data.ignition_directory.opt_keepalived.rendered,
  ]
  merge {
    source = "data:text/plain;base64,${base64encode(data.ignition_config.etcd_stage_1_base_config.rendered)}"
  }
}

data "ignition_file" "etc_haproxy_haproxy_cfg" {
  path = "/etc/haproxy/haproxy.cfg"
  content {
    content = <<-EOF
      # /etc/haproxy/haproxy.cfg
      #---------------------------------------------------------------------
      # Global settings
      #---------------------------------------------------------------------
      global
          log stdout format raw local0
          daemon
      #---------------------------------------------------------------------
      # common defaults that all the 'listen' and 'backend' sections will
      # use if not designated in their block
      #---------------------------------------------------------------------
      defaults
          mode                    http
          log                     global
          option                  httplog
          option                  dontlognull
          option http-server-close
          option forwardfor       except 127.0.0.0/8
          option                  redispatch
          retries                 1
          timeout http-request    10s
          timeout queue           20s
          timeout connect         5s
          timeout client          35s
          timeout server          35s
          timeout http-keep-alive 10s
          timeout check           10s
      #---------------------------------------------------------------------
      # apiserver frontend which proxies to the control plane nodes
      #---------------------------------------------------------------------
      frontend apiserver
        bind ${var.kubernetes_ha_ip}:6444
          mode tcp
          option tcplog
          default_backend apiserverbackend
      #---------------------------------------------------------------------
      # round robin balancing for apiserver
      #---------------------------------------------------------------------
      backend apiserverbackend
          mode tcp
          balance     roundrobin
          ${local.haproxy_cfg_backend}
    EOF
  }
}

data "ignition_file" "etc_keepalived_check_apiserver_sh" {
  path = "/opt/keepalived/check_apiserver.sh"
  content {
    content = <<-EOF
      #!/bin/bash
      curl --silent --max-time 2 --insecure https://localhost:6443/healthz -o /dev/null || exit 1
    EOF
  }
  mode = 493
}

data "ignition_file" "etc_sysctl_d_99-haproxy_conf" {
  path = "/etc/sysctl.d/99-haproxy.conf"
  content {
    content = "net.ipv4.ip_nonlocal_bind = 1"
  }
  mode = 420
}

data "ignition_systemd_unit" "haproxy_service" {
  name    = "haproxy.service"
  enabled = true
}

data "ignition_systemd_unit" "keepalived_service" {
  name    = "keepalived.service"
  enabled = true
}

data "ignition_directory" "opt_keepalived" {
  path = "/opt/keepalived"
}
