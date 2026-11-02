resource "terraform_data" "replace_triggers" {
  triggers_replace = local.replace_triggers
}

resource "libvirt_volume" "flatcar_disk" {
  name     = "${var.node.name}-data.qcow2"
  pool     = "default"
  capacity = var.node.disk_capacity_gb * 1024 * 1024 * 1024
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

resource "libvirt_domain" "flatcar_node" {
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
    bios = {
      reboot_timeout = 0
    }
  }

  features = {
    acpi = true
  }

  devices = {
    interfaces = [
      {
        boot = {
          order = 3
        }
        model = {
          type = "virtio"
        }
        source = {
          network = {
            network = var.network_name
            boot = {
              order = 1
            }
          }
        }
        mac = {
          address = var.node.mac_address
        }
      }
    ]
    disks = [
      {
        boot = {
          order = 2
        }
        source = {
          volume = {
            pool   = resource.libvirt_volume.flatcar_disk.pool
            volume = resource.libvirt_volume.flatcar_disk.name
          }
        }
        driver = {
          type = "qcow2"
        }
        target = {
          dev = "vda"
          bus = "virtio"
        }
      },
      {
        boot = {
          order = 1
        }
        device = "cdrom"
        target = {
          dev = "sda"
          bus = "sata"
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
