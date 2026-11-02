variable "cidr" {
  type = number
}

variable "name" {
  type = string
}

variable "nat_ports_end" {
  type    = number
  default = 65535
}

variable "nat_ports_start" {
  type    = number
  default = 1024
}

variable "network" {
  type = string
}

variable "node_names" {
  type = list(string)
}
