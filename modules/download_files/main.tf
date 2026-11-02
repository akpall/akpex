resource "terraform_data" "download" {
  input = {
    url  = var.url
    dest = abspath("${path.module}/downloads/${var.file}")
  }

  triggers_replace = [var.url, var.file]

  provisioner "local-exec" {
    environment = {
      DEST = self.input.dest
      URL  = self.input.url
    }
    command = <<-EOT
      set -eu
      mkdir -p "$(dirname "$DEST")"
      if [ -f "$DEST" ]; then echo "exists: $DEST"; exit 0; fi
      curl -fL --retry 3 -C - -o "$DEST.part" "$URL"
      mv "$DEST.part" "$DEST"
    EOT
  }

  provisioner "local-exec" {
    when = destroy
    environment = {
      DEST = try(self.input.dest, "")
    }
    command = <<-EOT
      rm -f "$DEST" "$DEST.part"
      rmdir "$(dirname "$DEST")" 2>/dev/null || true
    EOT
  }
}
