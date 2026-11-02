terraform {
  source = "${get_repo_root()}/modules/matchbox_node"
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
        ansible = {
          source = "ansible/ansible"
          version = "${values.provider_versions.ansible}"
        }
      }
    }
  EOF
}
