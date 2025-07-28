# =============================================================================
# AUTOMATIC WIREGUARD KEY GENERATION
# =============================================================================

# Generate Wireguard private key for cluster A using external command
resource "terraform_data" "cluster_consumer_wireguard_keys" {
  provisioner "local-exec" {
    command = <<-EOT
      mkdir -p /tmp/liqo-keys
      cd /tmp/liqo-keys
      
      # # Generate X25519 keys in PKCS#8 PEM format (like Go code)
      # openssl genpkey -algorithm X25519 -outform PEM -out cluster_consumer_private.key
      # openssl pkey -in cluster_consumer_private.key -pubout -outform PEM -out cluster_consumer_public.key

      wg genkey > cluster_consumer_private.key
      wg pubkey < cluster_consumer_private.key > cluster_consumer_public.key
      EOT
  }
}

# Generate Wireguard private key for cluster B using external command
resource "terraform_data" "cluster_provider_wireguard_keys" {
  provisioner "local-exec" {
    command = <<-EOT
      mkdir -p /tmp/liqo-keys
      cd /tmp/liqo-keys

      # # Generate X25519 keys in PKCS#8 PEM format (like Go code)
      # openssl genpkey -algorithm X25519 -outform PEM -out cluster_provider_private.key
      # openssl pkey -in cluster_provider_private.key -pubout -outform PEM -out cluster_provider_public.key

      wg genkey > cluster_provider_private.key
      wg pubkey < cluster_provider_private.key > cluster_provider_public.key
    EOT
  }
}

# Read generated keys using external data sources
data "external" "cluster_consumer_keys" {
  depends_on = [terraform_data.cluster_consumer_wireguard_keys]
  program = [
    "sh", "-c",
    "private=$(cat /tmp/liqo-keys/cluster_consumer_private.key); public=$(cat /tmp/liqo-keys/cluster_consumer_public.key); echo '{\"private_key\":\"'$private'\",\"public_key\":\"'$public'\"}'" 
  ]
}

data "external" "cluster_provider_keys" {
  depends_on = [terraform_data.cluster_provider_wireguard_keys]
  program = [
    "sh", "-c",
    "private=$(cat /tmp/liqo-keys/cluster_provider_private.key); public=$(cat /tmp/liqo-keys/cluster_provider_public.key); echo '{\"private_key\":\"'$private'\",\"public_key\":\"'$public'\"}'" 
  ]
}

# Local values using internally generated keys only
locals {
  cluster_consumer_private_key = data.external.cluster_consumer_keys.result.private_key
  cluster_consumer_public_key  = data.external.cluster_consumer_keys.result.public_key
  
  cluster_provider_private_key = data.external.cluster_provider_keys.result.private_key
  cluster_provider_public_key  = data.external.cluster_provider_keys.result.public_key
}
