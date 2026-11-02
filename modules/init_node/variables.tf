variable "cilium_version" {
  type = string
}

variable "dns_servers" {
  type = list(string)
}
variable "gateway" {
  type = string
}

variable "flatcar_initrd" {
  type = string
}

variable "flatcar_kernel" {
  type = string
}

variable "flatcar_network_cidr" {
  type = number
}

variable "haproxy_version" {
  type = string
}

variable "ip_address" {
  type = string
}

variable "keepalived_password" {
  type = string
}

variable "keepalived_version" {
  type = string
}

variable "kubernetes_ca_crt" {
  type = string
}

variable "kubernetes_ca_crt_hash" {
  type = string
}

variable "kubernetes_ca_key" {
  type = string
}

variable "kubernetes_certificate_key" {
  type = string
}

variable "kubernetes_config_version" {
  type = string
}

variable "kubernetes_ha_ip" {
  type = string
}

variable "kubernetes_token" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "matchbox_ca_crt" {
  type = string
}

variable "matchbox_client_crt" {
  type = string
}

variable "matchbox_client_key" {
  type = string
}

variable "matchbox_http_endpoint" {
  type = string
}

variable "matchbox_rpc_endpoint" {
  type = string
}

variable "network_name" {
  type = string
}

variable "node" {
  type = any
}

variable "node_ips" {
  type = map(string)
}

variable "nodes" {
  type = any
}
