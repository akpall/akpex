resource "terraform_data" "replace_triggers" {
  triggers_replace = local.replace_triggers
}

resource "libvirt_ignition" "flatcar_matchbox" {
  name    = "${var.node.name}.ign"
  content = data.ignition_config.flatcar-matchbox.rendered
}

resource "libvirt_volume" "flatcar_base" {
  name = "flatcar-base-${var.node.flatcar_channel}-${var.node.flatcar_version}"
  pool = "default"
  create = {
    content = {
      url = var.image
    }
  }

  target = {
    format = {
      type = "qcow2"
    }
  }
  lifecycle {
    replace_triggered_by = [
      terraform_data.replace_triggers
    ]
  }
}

resource "terraform_data" "system_volume" {
  triggers_replace = {
    vm_name  = var.node.name
    capacity = var.node.disk_capacity_gb * 1024 * 1024 * 1024
    ignition = libvirt_ignition.flatcar_matchbox.id
    base     = libvirt_volume.flatcar_base.id
  }
}

resource "libvirt_volume" "flatcar_matchbox_system" {
  name     = "${var.node.name}-system.qcow2"
  pool     = "default"
  capacity = var.node.disk_capacity_gb * 1024 * 1024 * 1024

  backing_store = {
    path = libvirt_volume.flatcar_base.path
    format = {
      type = "qcow2"
    }
  }

  target = {
    format = {
      type = "qcow2"
    }
  }

  lifecycle {
    replace_triggered_by = [
      terraform_data.replace_triggers
    ]
  }
}

resource "libvirt_domain" "flatcar_matchbox" {
  name        = var.node.name
  memory      = var.node.memory
  memory_unit = "MiB"
  vcpu        = var.node.vcpu
  type        = "kvm"
  autostart   = true
  running     = true

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
  }

  features = {
    acpi = true
  }

  sys_info = [
    {
      fw_cfg = {
        entry = [
          {
            name  = "opt/org.flatcar-linux/config"
            file  = libvirt_ignition.flatcar_matchbox.path
            value = ""
          }
        ]
      }
    }
  ]

  devices = {
    disks = [
      {
        driver = {
          name = "qemu"
          type = "qcow2"
        }
        target = {
          dev = "vda"
          bus = "virtio"
        }
        source = {
          volume = {
            pool   = libvirt_volume.flatcar_matchbox_system.pool
            volume = libvirt_volume.flatcar_matchbox_system.name
          }
        }
      }
    ]

    interfaces = [
      {
        model = {
          type = "virtio"
        }
        source = {
          network = {
            network = "flatcar-network"
          }
        }
        mac = {
          address = var.node.mac_address
        }
      }
    ]

    consoles = [
      {
        type        = "pty"
        target_type = "virtio"
      }
    ]

    graphics = [
      {
        spice = {

        }
      }
    ]
    videos = [
      {
        model = {
          type    = "virtio"
          primary = "yes"
          heads   = 1
        }
      }
    ]
  }
  lifecycle {
    replace_triggered_by = [
      terraform_data.replace_triggers
    ]
  }
}

resource "terraform_data" "flatcar_host_up" {
  depends_on       = [libvirt_domain.flatcar_matchbox]
  triggers_replace = [libvirt_domain.flatcar_matchbox.id]
}
