data "ignition_config" "flatcar-matchbox" {
  users = [
    data.ignition_user.core.rendered
  ]
  directories = [
    data.ignition_directory.var-lib-matchbox-assets-flatcar.rendered
  ]
  files = [
    data.ignition_file.etc_flatcar_enabled-sysext_conf.rendered,
    data.ignition_file.etc-systemd-network-static-eth0.rendered,
    data.ignition_file.etc-matchbox-server-crt.rendered,
    data.ignition_file.etc-matchbox-server-key.rendered,
    data.ignition_file.etc-matchbox-ca-crt.rendered,
  ]
  systemd = [
    data.ignition_systemd_unit.matchbox.rendered,
    data.ignition_systemd_unit.dnsmasq.rendered,
  ]
}

data "ignition_user" "core" {
  name                = "core"
  ssh_authorized_keys = concat(var.node.ssh_authorized_keys, [tls_private_key.ssh.public_key_openssh])
}

data "ignition_directory" "var-lib-matchbox-assets-flatcar" {
  path = "/var/lib/matchbox/assets/flatcar/${var.node.flatcar_version}"
}


data "ignition_file" "etc-systemd-network-static-eth0" {
  path = "/etc/systemd/network/eth0.network"
  mode = 420
  content {
    content = <<-EOF
      [Match]
      Name=eth0

      [Network]
      Address=${var.ip_address}/${var.cidr}
      Gateway=${var.gateway}
      DNS=${join(" ", var.dns_servers)}
    EOF
  }
}

data "ignition_file" "etc-matchbox-server-crt" {
  path = "/etc/matchbox/server.crt"
  mode = 384
  content {
    content = tls_locally_signed_cert.server.cert_pem
  }
}

data "ignition_file" "etc-matchbox-server-key" {
  path = "/etc/matchbox/server.key"
  mode = 384
  content {
    content = tls_private_key.server.private_key_pem
  }
}

data "ignition_file" "etc-matchbox-ca-crt" {
  path = "/etc/matchbox/ca.crt"
  mode = 384
  content {
    content = var.ca_cert_pem
  }
}

data "ignition_systemd_unit" "matchbox" {
  name    = "matchbox.service"
  content = <<-EOF
    [Unit]
    Description=matchbox service
    After=docker.service
    Requires=docker.service
    [Service]
    ExecStartPre=/usr/bin/mkdir -p /etc/matchbox
    ExecStart=/usr/bin/docker run \
              --name matchbox \
              --rm \
              -v /etc/matchbox:/etc/matchbox:Z,ro \
              -v /var/lib/matchbox:/var/lib/matchbox:Z \
              -p 8080:8080 \
              -p 8081:8081 \
              quay.io/poseidon/matchbox:v0.11.0-235-g328a414e \
              -address=0.0.0.0:8080 \
              -rpc-address=0.0.0.0:8081 \
              -log-level=debug
    ExecStop=/usr/bin/docker stop matchbox
    [Install]
    WantedBy=multi-user.target
  EOF
}

data "ignition_systemd_unit" "dnsmasq" {
  name    = "dnsmasq.service"
  content = <<-EOF
    [Unit]
    Description=matchbox service
    After=docker.service matchbox.service
    Requires=docker.service matchbox.service
    [Service]
    ExecStart=/usr/bin/docker run \
              --name dnsmasq \
              --rm \
              --cap-add=NET_ADMIN \
              --net=host \
              quay.io/poseidon/dnsmasq:v0.5.0-47-g28ff327 \
              -d \
              -q \
              --dhcp-range=192.168.100.1,proxy,255.255.255.0 \
              --enable-tftp \
              --tftp-root=/var/lib/tftpboot \
              --dhcp-userclass=set:ipxe,iPXE \
              --pxe-service=tag:#ipxe,x86PC,"PXE chainload to iPXE",undionly.kpxe \
              --pxe-service=tag:ipxe,x86PC,"iPXE",${local.http_endpoint}/boot.ipxe \
              --pxe-service=tag:#ipxe,X86-64_EFI,"PXE chainload to iPXE UEFI",ipxe.efi \
              --pxe-service=tag:ipxe,X86-64_EFI,"iPXE UEFI",${local.http_endpoint}/boot.ipxe \
              --log-queries \
              --log-dhcp \
              --port=0
    ExecStop=/usr/bin/docker stop dnsmasq
    [Install]
    WantedBy=multi-user.target
  EOF
}

data "ignition_file" "etc_flatcar_enabled-sysext_conf" {
  path = "/etc/flatcar/enabled-sysext.conf"
  mode = 384
  content {
    content = <<-EOF
      python
    EOF
  }
}
