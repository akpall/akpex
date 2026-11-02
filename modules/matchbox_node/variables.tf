variable "node" {
  type = object({
    disk_capacity_gb    = number
    flatcar_channel     = string
    flatcar_version     = string
    mac_address         = string
    memory              = number
    name                = string
    ssh_authorized_keys = list(string)
    vcpu                = number
  })
}

variable "dns_servers" {
  type = list(string)
}

variable "cidr" {
  type = number
}

variable "ip_address" {
  type = string
}

variable "gateway" {
  type = string
}

variable "algorithm" {
  type    = string
  default = "ED25519"

  validation {
    condition     = contains(["RSA", "ECDSA", "ED25519"], var.algorithm)
    error_message = "algorithm must be one of: [\"RSA\", \"ECDSA\", \"ED25519\"]"
  }
}

variable "ecdsa_curve" {
  type    = string
  default = "P384"

  validation {
    condition     = contains(["P224", "P256", "P384", "P521"], var.ecdsa_curve)
    error_message = "ecdsa_curve must be one of: [\"P224\", \"P256\", \"P384\", \"P521\"]"
  }
}

variable "rsa_bits" {
  type    = number
  default = 4096
}

variable "ca_cert_pem" {
  type = string
}

variable "ca_key_pem" {
  type = string
}

variable "matchbox_assets_path" {
  type = map(string)
}

variable "image" {
  type = string
}
