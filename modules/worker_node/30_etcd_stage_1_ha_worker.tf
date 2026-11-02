data "ignition_config" "etcd_stage_1_ha_worker" {
  systemd = [
    data.ignition_systemd_unit.kubeadm_service_worker.rendered,
  ]
  merge {
    source = "data:text/plain;base64,${base64encode(data.ignition_config.etcd_stage_1_ha.rendered)}"
  }
}

data "ignition_systemd_unit" "kubeadm_service_worker" {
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
      --ignore-preflight-errors=FileAvailable--etc-kubernetes-pki-ca.crt
    ExecStartPre=/usr/bin/mkdir /home/core/.kube
    ExecStartPre=/usr/bin/cp /etc/kubernetes/admin.conf /home/core/.kube/config
    ExecStart=/usr/bin/chown -R core:core /home/core/.kube
    [Install]
    WantedBy=multi-user.target
  EOF
}
