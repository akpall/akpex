output "path" {
  value = abspath("${path.module}/downloads/${var.file}")
}
