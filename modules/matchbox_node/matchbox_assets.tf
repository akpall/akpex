resource "ansible_playbook" "playbook" {
  playbook   = "playbook.yaml"
  name       = var.node.name
  replayable = true

  extra_vars = {
    ansible_host                 = var.ip_address
    ansible_ssh_common_args      = "-o StrictHostKeyChecking=no -o IdentityAgent=none"
    ansible_ssh_private_key_file = abspath("${path.module}/.ssh/${var.node.name}.key")
    ansible_user                 = "core"
    matchbox_assets_path         = jsonencode(var.matchbox_assets_path)
  }

  depends_on = [terraform_data.flatcar_host_up]
}
