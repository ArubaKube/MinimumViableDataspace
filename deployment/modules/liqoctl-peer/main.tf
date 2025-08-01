# Liqoctl Peer Module
# This module uses liqoctl CLI to establish peering between clusters

# Create a temporary directory for liqoctl
resource "null_resource" "liqoctl_download" {
  # Trigger re-execution when Terraform is applied
  triggers = {
    always_run = timestamp()
  }

  provisioner "local-exec" {
    command = <<-EOT
      # Create temp directory
      TEMP_DIR=$(mktemp -d)
      echo "Downloading liqoctl to: $TEMP_DIR"
      
      # Download and extract liqoctl
      curl --fail -LS "https://github.com/liqotech/liqo/releases/download/v1.0.1/liqoctl-linux-amd64.tar.gz" | tar -xz -C "$TEMP_DIR"
      
      # Make it executable
      chmod +x "$TEMP_DIR/liqoctl"
      
      # Store the path for the next resource
      echo "$TEMP_DIR/liqoctl" > /tmp/liqoctl_path
    EOT
  }
}

resource "null_resource" "liqoctl_peer" {
  # Depend on the download resource
  depends_on = [null_resource.liqoctl_download]
  
  # Trigger re-execution when any of the input variables change
  triggers = {
    local_kubeconfig    = var.local_kubeconfig_path
    remote_kubeconfig   = var.remote_kubeconfig_path
    in_band            = var.in_band
    gw_client_address  = var.gw_client_address
  }

  provisioner "local-exec" {
    command = <<-EOT
      # Get the liqoctl path from the download step
      LIQOCTL_PATH=$(cat /tmp/liqoctl_path)
      
      # Execute the peering command
      "$LIQOCTL_PATH" peer --remote-kubeconfig ${var.remote_kubeconfig_path} \
        --kubeconfig ${var.local_kubeconfig_path} \
        ${var.in_band ? "--in-band" : ""} \
        ${var.gw_client_address != "" ? "--gw-client-address ${var.gw_client_address}" : ""}
    EOT
  }

  # Optional: Add a destroy provisioner to unpeer when the resource is destroyed
  provisioner "local-exec" {
    when    = destroy
    command = <<-EOT
      # Get the liqoctl path from the download step
      LIQOCTL_PATH=$(cat /tmp/liqoctl_path)
      
      # Execute the unpeering command
      "$LIQOCTL_PATH" unpeer --remote-kubeconfig ${self.triggers.remote_kubeconfig} \
        --kubeconfig ${self.triggers.local_kubeconfig} || true
    EOT
  }
}

# Output the peering status
output "peering_completed" {
  value = null_resource.liqoctl_peer.id
  description = "Indicates that the peering process has been completed"
}
