terraform {
  source = "${get_repo_root()}/modules/worker_node"
}

inputs = values

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    terraform {
      required_providers {
        libvirt = {
          source  = "dmacvicar/libvirt"
          version = "${values.provider_versions.libvirt}"
        }
        ignition = {
          source = "community-terraform-providers/ignition"
          version = "${values.provider_versions.ignition}"
        }
        matchbox = {
          source = "poseidon/matchbox"
          version = "${values.provider_versions.matchbox}"
        }
      }
    }
    provider "matchbox" {
        endpoint    = var.matchbox_rpc_endpoint
        client_cert = var.matchbox_client_crt
        client_key  = var.matchbox_client_key
        ca          = var.matchbox_ca_crt
    }
  EOF
}
