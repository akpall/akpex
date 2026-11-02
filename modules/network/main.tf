resource "libvirt_network" "network" {
  autostart = true
  name      = var.name
  forward = {
    mode = "nat"
    nat = {
      ports = [
        {
          start = var.nat_ports_start
          end   = var.nat_ports_end
        }
      ]
    }
  }
  ips = [
    {
      address = local.gateway
      netmask = local.netmask
      dhcp = {
        ranges = [
          {
            start = local.dhcp_start
            end   = local.dhcp_end
          }
        ]
      }
    }
  ]
  dns = {
    enable = "yes"
  }
}
