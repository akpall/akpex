terraform {
  source = "${get_repo_root()}/modules/network"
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
      }
    }
  EOF
}
