data "ignition_config" "etcd_stage_1_ha_init" {
  systemd = [
    data.ignition_systemd_unit.kubeadm_service_init.rendered,
    data.ignition_systemd_unit.cilium_service.rendered,
  ]
  files = [
    data.ignition_file.etc_systemd_network_00_eth0_network_init.rendered,
    data.ignition_file.etc_keepalived_keepalived_conf_init.rendered,
  ]
  merge {
    source = "data:text/plain;base64,${base64encode(data.ignition_config.etcd_stage_1_ha.rendered)}"
  }
}

data "ignition_systemd_unit" "kubeadm_service_init" {
  name    = "kubeadm.service"
  enabled = true
  content = <<-EOF
    [Unit]
    StartLimitInterval=200
    StartLimitBurst=5
    Description=Kubeadm service
    Requires=haproxy.service
    After=haproxy.service
    ConditionPathExists=!/etc/kubernetes/kubelet.conf
    [Service]
    # We skip kube-proxy because we install cilium
    ExecStartPre=/usr/bin/kubeadm init \
      --control-plane-endpoint ${var.kubernetes_ha_ip}:6444 \
      --skip-phases=addon/kube-proxy \
      --token ${var.kubernetes_token} \
      --upload-certs \
      --certificate-key ${var.kubernetes_certificate_key}
    ExecStartPre=/usr/bin/mkdir /home/core/.kube
    ExecStartPre=/usr/bin/cp /etc/kubernetes/admin.conf /home/core/.kube/config
    ExecStart=/usr/bin/chown -R core:core /home/core/.kube
    [Install]
    WantedBy=multi-user.target
  EOF
}

data "ignition_systemd_unit" "cilium_service" {
  name    = "cilium.service"
  enabled = true
  content = <<-EOF
    [Unit]
    Description=Install Cilium as Kubernetes CNI
    Requires=kubeadm.service
    After=kubeadm.service
    [Service]
    Environment=KUBECONFIG='/home/core/.kube/config'
    ExecStart=/usr/local/bin/cilium install --set kubeProxyReplacement=true --namespace=kube-system
    [Install]
    WantedBy=multi-user.target
  EOF
}

data "ignition_file" "etc_systemd_network_00_eth0_network_init" {
  path = "/etc/systemd/network/00-eth0.network"
  content {
    content = <<-EOF
      [Match]
      Name=eth0

      [Network]
      Address=${var.ip_address}/${var.flatcar_network_cidr}
      Gateway=${var.gateway}
      DNS=${join(" ", var.dns_servers)}
    EOF
  }
}


data "ignition_file" "etc_keepalived_keepalived_conf_init" {
  path = "/etc/keepalived/keepalived.conf"
  content {
    content = <<-EOF
      ! /etc/keepalived/keepalived.conf
      ! Configuration File for keepalived
      global_defs {
          router_id LVS_DEVEL
      }
      vrrp_script check_apiserver {
        script "/opt/keepalived/check_apiserver.sh"
        interval 3
        weight -2
        fall 10
        rise 2
      }
      vrrp_instance VI_1 {
          state MASTER
          interface eth0
          virtual_router_id 51
          priority ${var.node.keepalived_priority}
          authentication {
              auth_type PASS
              auth_pass kubevip
          }
          virtual_ipaddress {
              ${var.kubernetes_ha_ip}/${var.flatcar_network_cidr}
          }
          track_script {
              check_apiserver
          }
      }
    EOF
  }
}
