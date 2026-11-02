resource "matchbox_profile" "flatcar-etcd-stage-0" {
  name         = "${var.node.name}-stage-0"
  raw_ignition = data.ignition_config.etcd_stage_0_installer.rendered
  kernel       = var.flatcar_kernel
  initrd = [
    var.flatcar_initrd,
  ]
  args = [
    "initrd=flatcar_production_pxe_image.cpio.gz",
    "flatcar.config.url=${var.matchbox_http_endpoint}/ignition?mac=$${mac:hexhyp}",
    "flatcar.first_boot=yes",
  ]
}

resource "matchbox_profile" "flatcar-etcd-init-stage-1" {
  name         = "${var.node.name}-init-stage-1"
  raw_ignition = data.ignition_config.etcd_stage_1_ha_init.rendered
}
