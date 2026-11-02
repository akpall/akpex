terraform {
  source = "${get_repo_root()}/modules/kubernetes_ca"
}

inputs = values
