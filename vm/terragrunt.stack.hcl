locals {
  nodes = {
    "matchbox-node" = {
      name                = "matchbox-node"
      role                = "matchbox"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:00"
      memory              = 2048
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node1" = {
      name                = "flatcar-node1"
      role                = "init"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:01"
      keepalived_priority = 100
      memory              = 4096
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node2" = {
      name                = "flatcar-node2"
      role                = "join"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:02"
      keepalived_priority = 99
      memory              = 4096
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node3" = {
      name                = "flatcar-node3"
      role                = "join"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:03"
      keepalived_priority = 98
      memory              = 4096
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node4" = {
      name                = "flatcar-node4"
      role                = "worker"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:04"
      memory              = 8192
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node5" = {
      name                = "flatcar-node5"
      role                = "worker"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:05"
      memory              = 8192
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node6" = {
      name                = "flatcar-node6"
      role                = "worker"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:06"
      memory              = 8192
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node7" = {
      name                = "flatcar-node7"
      role                = "worker"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:07"
      memory              = 8192
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "flatcar-node8" = {
      name                = "flatcar-node8"
      role                = "worker"
      disk_capacity_gb    = 20
      flatcar_channel     = local.flatcar_channel
      flatcar_version     = local.flatcar_version
      mac_address         = "52:54:00:00:00:08"
      memory              = 8192
      ssh_authorized_keys = local.ssh_authorized_keys
      vcpu                = 2
    }
    "kubernetes_ha" = {}
  }

  node_names = sort(keys(local.nodes))

  flatcar_channel = "stable"
  flatcar_version = "4757.2.4"
  flatcar_url     = "https://${local.flatcar_channel}.release.flatcar-linux.net/amd64-usr/${local.flatcar_version}"

  flatcar = {
    channel = local.flatcar_channel
    version = local.flatcar_version
    url     = local.flatcar_url
    initrd  = "/assets/flatcar/${local.flatcar_version}/flatcar_production_pxe_image.cpio.gz"
    kernel  = "/assets/flatcar/${local.flatcar_version}/flatcar_production_pxe.vmlinuz"
    files = {
      "${local.flatcar_version}/flatcar_production_image.bin.bz2"     = "${local.flatcar_url}/flatcar_production_image.bin.bz2"
      "${local.flatcar_version}/flatcar_production_image.bin.bz2.sig" = "${local.flatcar_url}/flatcar_production_image.bin.bz2.sig"
      "${local.flatcar_version}/flatcar_production_pxe.vmlinuz"       = "${local.flatcar_url}/flatcar_production_pxe.vmlinuz"
      "${local.flatcar_version}/flatcar_production_pxe_image.cpio.gz" = "${local.flatcar_url}/flatcar_production_pxe_image.cpio.gz"
      "${local.flatcar_version}/flatcar_production_qemu_image.img"    = "${local.flatcar_url}/flatcar_production_qemu_image.img"
    }
  }

  kubernetes = {
    certificate_key = "7192c6140750450dae767c0faa7edf4c7f93af78b31105b3c2eac55c791791e8"
    token           = "abcdef.0123456789abcdef"
    config_version  = "1.37"
    version         = "1.37.3"
  }

  haproxy = {
    version = "3.4.9"
  }

  keepalived = {
    version  = "2.4.3"
    password = 12345678
  }

  cilium = {
    version = "0.20.3"
  }

  ssh_authorized_keys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOpw3cIAdtWOYUkb6UOAIcLuRzItoo4oZMzr/hzZYq4E openpgp:0xFAAA0172"]

  provider_versions = {
    libvirt  = "~> 0.9.9"
    ignition = "~> 2.1.0,<2.2.0"
    matchbox = "~> 0.5.4"
    ansible  = "~> 1.5.1"
  }
}

unit "flatcar_network" {
  source = "${get_repo_root()}/units/network"
  path   = "flatcar_network"
  values = {
    name              = "flatcar-network"
    network           = "192.168.100.0"
    cidr              = 24
    node_names        = local.node_names
    provider_versions = local.provider_versions
  }
}

unit "matchbox_ca" {
  source = "../units/root_ca"
  path   = "matchbox_ca"
  values = {
    allowed_uses          = ["digital_signature", "cert_signing"]
    common_name           = "matchbox-ca"
    validity_period_hours = 87600
    algorithm             = "ECDSA"
  }
}

unit "kubernetes_ca" {
  source = "../units/kubernetes_ca"
  path   = "kubernetes_ca"
  values = {
    allowed_uses          = ["digital_signature", "cert_signing"]
    common_name           = "kubernetes-ca"
    validity_period_hours = 87600
    algorithm             = "ECDSA"
  }
}

unit "download_files" {
  expansion {
    for_each = local.flatcar.files
  }
  source = "${get_repo_root()}/units/download_files"
  path   = "download_files/${each.key}"
  values = {
    file = each.key
    url  = each.value
  }
}

unit "matchbox_node" {
  source = "${get_repo_root()}/units/matchbox_node"
  path   = "matchbox_node"
  autoinclude {
    dependency "flatcar_network" {
      config_path = unit.flatcar_network.path
      mock_outputs = {
        gateway = "mock-flatcar_network-gateway"
        cidr    = 0
        node_ip = {
        }
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_ca" {
      config_path = unit.matchbox_ca.path
      mock_outputs = {
        certificate = "mock-matchbox_ca-certificate"
        key         = "mock-matchbox_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "download_files" {
      expansion {
        for_each = local.flatcar.files
      }
      config_path = unit.download_files[each.key].path
      mock_outputs = {
        path = "mock-${each.key}"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    inputs = {
      dns_servers = [
        dependency.flatcar_network.outputs.gateway
      ]
      ip_address  = dependency.flatcar_network.outputs.node_ip["matchbox-node"]
      cidr        = dependency.flatcar_network.outputs.cidr
      gateway     = dependency.flatcar_network.outputs.gateway
      ca_cert_pem = dependency.matchbox_ca.outputs.crt
      ca_key_pem  = dependency.matchbox_ca.outputs.key
      matchbox_assets_path = {
        for file, path in dependency.download_files : file => path.outputs.path
      }
      image = dependency.download_files["${local.flatcar_version}/flatcar_production_qemu_image.img"].outputs.path
    }
  }
  values = {
    node              = local.nodes["matchbox-node"]
    provider_versions = local.provider_versions
  }
}

unit "init_node" {
  source = "${get_repo_root()}/units/init_node"
  path   = "init_node"
  autoinclude {
    dependency "flatcar_network" {
      config_path = unit.flatcar_network.path
      mock_outputs = {
        gateway = "mock-flatcar_network-gateway"
        cidr    = 0
        node_ip = {}
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_ca" {
      config_path = unit.matchbox_ca.path
      mock_outputs = {
        certificate = "mock-matchbox_ca-certificate"
        key         = "mock-matchbox_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_node" {
      config_path = unit.matchbox_node.path
      mock_outputs = {
        client_certificate_pem = "mock-client_certificate_pem"
        client_certificate_key = "mock-client_certificate_key"
        http_endpoint          = "mock-http_endpoint"
        rpc_endpoint           = "mock-rpc_endpoint"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "kubernetes_ca" {
      config_path = unit.kubernetes_ca.path
      mock_outputs = {
        crt      = "mock-kubernetes_ca-crt"
        crt_hash = "mock-kubernetes_ca-crt_hash"
        key      = "mock-kubernetes_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    inputs = {
      dns_servers = [
        dependency.flatcar_network.outputs.gateway
      ]
      ip_address             = dependency.flatcar_network.outputs.node_ip["flatcar-node1"]
      flatcar_network_cidr   = dependency.flatcar_network.outputs.cidr
      gateway                = dependency.flatcar_network.outputs.gateway
      matchbox_client_crt    = dependency.matchbox_node.outputs.client_certificate_pem
      matchbox_client_key    = dependency.matchbox_node.outputs.client_certificate_key
      matchbox_ca_crt        = dependency.matchbox_ca.outputs.crt
      matchbox_http_endpoint = dependency.matchbox_node.outputs.http_endpoint
      matchbox_rpc_endpoint  = dependency.matchbox_node.outputs.rpc_endpoint
      kubernetes_ca_crt_hash = dependency.kubernetes_ca.outputs.crt_hash
      kubernetes_ca_key      = dependency.kubernetes_ca.outputs.key
      kubernetes_ca_crt      = dependency.kubernetes_ca.outputs.crt
      kubernetes_ha_ip       = dependency.flatcar_network.outputs.node_ip["kubernetes_ha"]
      network_name           = dependency.flatcar_network.outputs.name
      node_ips               = dependency.flatcar_network.outputs.node_ip
    }
  }
  values = {
    nodes                      = local.nodes
    node                       = local.nodes["flatcar-node1"]
    provider_versions          = local.provider_versions
    kubernetes_token           = local.kubernetes.token
    kubernetes_certificate_key = local.kubernetes.certificate_key
    kubernetes_version         = local.kubernetes.version
    kubernetes_config_version  = local.kubernetes.config_version
    flatcar_initrd             = local.flatcar.initrd
    flatcar_kernel             = local.flatcar.kernel
    keepalived_version         = local.keepalived.version
    cilium_version             = local.cilium.version
    keepalived_password        = local.keepalived.password
    haproxy_version            = local.haproxy.version
  }
}

unit "join_node" {
  expansion {
    for_each = {
      for k, v in local.nodes : k => v
      if try(v.role, "") == "join"
    }
  }
  source = "${get_repo_root()}/units/join_node"
  path   = "join_node/${each.key}"
  autoinclude {
    dependency "flatcar_network" {
      config_path = unit.flatcar_network.path
      mock_outputs = {
        gateway = "mock-flatcar_network-gateway"
        cidr    = 0
        node_ip = {}
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_ca" {
      config_path = unit.matchbox_ca.path
      mock_outputs = {
        certificate = "mock-matchbox_ca-certificate"
        key         = "mock-matchbox_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_node" {
      config_path = unit.matchbox_node.path
      mock_outputs = {
        client_certificate_pem = "mock-client_certificate_pem"
        client_certificate_key = "mock-client_certificate_key"
        http_endpoint          = "mock-http_endpoint"
        rpc_endpoint           = "mock-rpc_endpoint"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "kubernetes_ca" {
      config_path = unit.kubernetes_ca.path
      mock_outputs = {
        crt      = "mock-kubernetes_ca-crt"
        crt_hash = "mock-kubernetes_ca-crt_hash"
        key      = "mock-kubernetes_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    inputs = {
      dns_servers = [
        dependency.flatcar_network.outputs.gateway
      ]
      ip_address             = dependency.flatcar_network.outputs.node_ip["${each.key}"]
      flatcar_network_cidr   = dependency.flatcar_network.outputs.cidr
      gateway                = dependency.flatcar_network.outputs.gateway
      matchbox_client_crt    = dependency.matchbox_node.outputs.client_certificate_pem
      matchbox_client_key    = dependency.matchbox_node.outputs.client_certificate_key
      matchbox_ca_crt        = dependency.matchbox_ca.outputs.crt
      matchbox_http_endpoint = dependency.matchbox_node.outputs.http_endpoint
      matchbox_rpc_endpoint  = dependency.matchbox_node.outputs.rpc_endpoint
      kubernetes_ca_crt_hash = dependency.kubernetes_ca.outputs.crt_hash
      kubernetes_ca_key      = dependency.kubernetes_ca.outputs.key
      kubernetes_ca_crt      = dependency.kubernetes_ca.outputs.crt
      kubernetes_ha_ip       = dependency.flatcar_network.outputs.node_ip["kubernetes_ha"]
      network_name           = dependency.flatcar_network.outputs.name
      node_ips               = dependency.flatcar_network.outputs.node_ip
    }
    dependencies {
      paths = [unit.init_node.path]
    }
  }
  values = {
    nodes                      = local.nodes
    node                       = local.nodes["${each.key}"]
    provider_versions          = local.provider_versions
    kubernetes_token           = local.kubernetes.token
    kubernetes_certificate_key = local.kubernetes.certificate_key
    kubernetes_version         = local.kubernetes.version
    kubernetes_config_version  = local.kubernetes.config_version
    flatcar_initrd             = local.flatcar.initrd
    flatcar_kernel             = local.flatcar.kernel
    keepalived_version         = local.keepalived.version
    cilium_version             = local.cilium.version
    keepalived_password        = local.keepalived.password
    haproxy_version            = local.haproxy.version
  }
}


unit "worker_node" {
  expansion {
    for_each = {
      for k, v in local.nodes : k => v
      if try(v.role, "") == "worker"
    }
  }
  source = "${get_repo_root()}/units/worker_node"
  path   = "worker_node/${each.key}"
  autoinclude {
    dependency "flatcar_network" {
      config_path = unit.flatcar_network.path
      mock_outputs = {
        gateway = "mock-flatcar_network-gateway"
        cidr    = 0
        node_ip = {}
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_ca" {
      config_path = unit.matchbox_ca.path
      mock_outputs = {
        certificate = "mock-matchbox_ca-certificate"
        key         = "mock-matchbox_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "matchbox_node" {
      config_path = unit.matchbox_node.path
      mock_outputs = {
        client_certificate_pem = "mock-client_certificate_pem"
        client_certificate_key = "mock-client_certificate_key"
        http_endpoint          = "mock-http_endpoint"
        rpc_endpoint           = "mock-rpc_endpoint"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    dependency "kubernetes_ca" {
      config_path = unit.kubernetes_ca.path
      mock_outputs = {
        crt      = "mock-kubernetes_ca-crt"
        crt_hash = "mock-kubernetes_ca-crt_hash"
        key      = "mock-kubernetes_ca-key"
      }
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "output"]
    }
    inputs = {
      dns_servers = [
        dependency.flatcar_network.outputs.gateway
      ]
      ip_address             = dependency.flatcar_network.outputs.node_ip["${each.key}"]
      flatcar_network_cidr   = dependency.flatcar_network.outputs.cidr
      gateway                = dependency.flatcar_network.outputs.gateway
      matchbox_client_crt    = dependency.matchbox_node.outputs.client_certificate_pem
      matchbox_client_key    = dependency.matchbox_node.outputs.client_certificate_key
      matchbox_ca_crt        = dependency.matchbox_ca.outputs.crt
      matchbox_http_endpoint = dependency.matchbox_node.outputs.http_endpoint
      matchbox_rpc_endpoint  = dependency.matchbox_node.outputs.rpc_endpoint
      kubernetes_ca_crt_hash = dependency.kubernetes_ca.outputs.crt_hash
      kubernetes_ca_key      = dependency.kubernetes_ca.outputs.key
      kubernetes_ca_crt      = dependency.kubernetes_ca.outputs.crt
      kubernetes_ha_ip       = dependency.flatcar_network.outputs.node_ip["kubernetes_ha"]
      network_name           = dependency.flatcar_network.outputs.name
      node_ips               = dependency.flatcar_network.outputs.node_ip
    }
    dependencies {
      paths = [unit.init_node.path]
    }
  }
  values = {
    nodes                      = local.nodes
    node                       = local.nodes["${each.key}"]
    provider_versions          = local.provider_versions
    kubernetes_token           = local.kubernetes.token
    kubernetes_certificate_key = local.kubernetes.certificate_key
    kubernetes_version         = local.kubernetes.version
    kubernetes_config_version  = local.kubernetes.config_version
    flatcar_initrd             = local.flatcar.initrd
    flatcar_kernel             = local.flatcar.kernel
    keepalived_version         = local.keepalived.version
    cilium_version             = local.cilium.version
    keepalived_password        = local.keepalived.password
    haproxy_version            = local.haproxy.version
  }
}
