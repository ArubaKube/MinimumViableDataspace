# =============================================================================
# AUTOMATIC WIREGUARD KEY GENERATION
# =============================================================================

# Generate Wireguard private key for cluster A using external command
resource "terraform_data" "cluster_a_wireguard_keys" {
  # Add a trigger to force regeneration when keys don't exist
  triggers_replace = {
    always_run = timestamp()
  }
  
  provisioner "local-exec" {
    command = <<-EOT
      mkdir -p /tmp/liqo-keys
      cd /tmp/liqo-keys
      
      # # Generate X25519 keys in PKCS#8 PEM format (like Go code)
      # openssl genpkey -algorithm X25519 -outform PEM -out cluster_a_private.key
      # openssl pkey -in cluster_a_private.key -pubout -outform PEM -out cluster_a_public.key

      wg genkey > cluster_a_private.key
      wg pubkey < cluster_a_private.key > cluster_a_public.key
      EOT
  }
}

# Generate Wireguard private key for cluster B using external command
resource "terraform_data" "cluster_b_wireguard_keys" {
  # Add a trigger to force regeneration when keys don't exist
  triggers_replace = {
    always_run = timestamp()
  }
  
  provisioner "local-exec" {
    command = <<-EOT
      mkdir -p /tmp/liqo-keys
      cd /tmp/liqo-keys

      # # Generate X25519 keys in PKCS#8 PEM format (like Go code)
      # openssl genpkey -algorithm X25519 -outform PEM -out cluster_b_private.key
      # openssl pkey -in cluster_b_private.key -pubout -outform PEM -out cluster_b_public.key

      wg genkey > cluster_b_private.key
      wg pubkey < cluster_b_private.key > cluster_b_public.key
    EOT
  }
}

# Read generated keys using external data sources
data "external" "cluster_a_keys" {
  depends_on = [terraform_data.cluster_a_wireguard_keys]
  program = [
    "sh", "-c",
    "private=$(cat /tmp/liqo-keys/cluster_a_private.key); public=$(cat /tmp/liqo-keys/cluster_a_public.key); echo '{\"private_key\":\"'$private'\",\"public_key\":\"'$public'\"}'" 
  ]
}

data "external" "cluster_b_keys" {
  depends_on = [terraform_data.cluster_b_wireguard_keys]
  program = [
    "sh", "-c",
    "private=$(cat /tmp/liqo-keys/cluster_b_private.key); public=$(cat /tmp/liqo-keys/cluster_b_public.key); echo '{\"private_key\":\"'$private'\",\"public_key\":\"'$public'\"}'" 
  ]
}

# Local values using internally generated keys only
locals {
  cluster_a_private_key = data.external.cluster_a_keys.result.private_key
  cluster_a_public_key  = data.external.cluster_a_keys.result.public_key
  
  cluster_b_private_key = data.external.cluster_b_keys.result.private_key
  cluster_b_public_key  = data.external.cluster_b_keys.result.public_key
}
