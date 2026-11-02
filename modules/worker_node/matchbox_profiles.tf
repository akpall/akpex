resource "matchbox_profile" "worker" {
  name         = "${var.node.name}-worker"
  raw_ignition = data.ignition_config.etcd_stage_1_ha_worker.rendered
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
