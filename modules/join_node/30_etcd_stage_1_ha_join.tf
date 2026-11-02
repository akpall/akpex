data "ignition_config" "etcd_stage_1_ha_join" {
  systemd = [
    data.ignition_systemd_unit.kubeadm_service_join.rendered,
  ]
  files = [
    data.ignition_file.etc_systemd_network_00_eth0_network_join.rendered,
    data.ignition_file.etc_keepalived_keepalived_conf_join.rendered,
  ]
  merge {
    source = "data:text/plain;base64,${base64encode(data.ignition_config.etcd_stage_1_ha.rendered)}"
  }
}

data "ignition_systemd_unit" "kubeadm_service_join" {
  name    = "kubeadm.service"
  enabled = true
  content = <<-EOF
    [Unit]
    Description=Kubeadm service
    Requires=containerd.service
    After=containerd.service
    ConditionPathExists=!/etc/kubernetes/kubelet.conf
    StartLimitIntervalSec=0
    [Service]
    Restart=on-failure
    RestartSec=30
    TimeoutStartSec=0
    ExecStartPre=/usr/bin/kubeadm config images pull
    ExecStartPre=/usr/bin/sh -c 'while ! nc -z ${var.kubernetes_ha_ip} 6444; do sleep 5; done'
    ExecStartPre=/usr/bin/kubeadm join ${var.kubernetes_ha_ip}:6444 \
      --token ${var.kubernetes_token} \
      --discovery-token-ca-cert-hash sha256:${var.kubernetes_ca_crt_hash} \
      --ignore-preflight-errors=FileAvailable--etc-kubernetes-pki-ca.crt \
      --control-plane \
      --certificate-key ${var.kubernetes_certificate_key}
    ExecStartPre=/usr/bin/mkdir /home/core/.kube
    ExecStartPre=/usr/bin/cp /etc/kubernetes/admin.conf /home/core/.kube/config
    ExecStart=/usr/bin/chown -R core:core /home/core/.kube
    [Install]
    WantedBy=multi-user.target
  EOF
}


data "ignition_file" "etc_systemd_network_00_eth0_network_join" {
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


data "ignition_file" "etc_keepalived_keepalived_conf_join" {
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
