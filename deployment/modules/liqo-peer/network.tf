# =============================================================================
# CLUSTER A RESOURCES (with cluster B as the remote peer)
# =============================================================================

# Configuration CR on cluster A with cluster B's network information
resource "kubernetes_manifest" "configuration_consumer" {
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "Configuration"
    metadata = {
      name      = "configuration"
      namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_provider_id
      }
    }
    spec = {
      remote = {
        cidr = {
          external = [var.cluster_provider_external_cidr]
          pod      = [var.cluster_provider_pod_cidr]
        }
      }
    }
  }
}

# Secret containing cluster A's Wireguard key pair
resource "kubernetes_secret" "wireguard_keys_consumer" {
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  metadata {
    name      = "gw-keys"
    namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
    labels = {
      "liqo.io/remote-cluster-id"        = var.cluster_provider_id
      "networking.liqo.io/gateway-resource" = "true"
    }
  }

  type = "Opaque"

  binary_data = {
    privateKey = local.cluster_consumer_private_key
    publicKey  = local.cluster_consumer_public_key
  }
}

# PublicKey CR on cluster consumer containing cluster provider's Wireguard public key
resource "kubernetes_manifest" "remote_public_key_consumer" {
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "PublicKey"
    metadata = {
      name      = "gw-publickey"
      namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id"        = var.cluster_provider_id
        "networking.liqo.io/gateway-resource" = "true"
      }
    }
    spec = {
      publicKey = local.cluster_provider_public_key
    }
  }
}

# =============================================================================
# CLUSTER B RESOURCES (with cluster A as the remote peer)
# =============================================================================

# Configuration CR on cluster provider containing cluster consumer's network information
resource "kubernetes_manifest" "configuration_provider" {
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "Configuration"
    metadata = {
      name      = "configuration"
      namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_consumer_id
      }
    }
    spec = {
      remote = {
        cidr = {
          external = [var.cluster_consumer_external_cidr]
          pod      = [var.cluster_consumer_pod_cidr]
        }
      }
    }
  }
}

# Secret containing cluster B's Wireguard key pair
resource "kubernetes_secret" "wireguard_keys_provider" {
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  metadata {
    name      = "gw-keys"
    namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
    labels = {
      "liqo.io/remote-cluster-id"        = var.cluster_consumer_id
      "networking.liqo.io/gateway-resource" = "true"
    }
  }

  type = "Opaque"

  binary_data = {
    privateKey = local.cluster_provider_private_key
    publicKey  = local.cluster_provider_public_key
  }
}

# PublicKey CR on cluster B containing cluster A's Wireguard public key
resource "kubernetes_manifest" "remote_public_key_provider" {
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "PublicKey"
    metadata = {
      name      = "gw-publickey"
      namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id"        = var.cluster_consumer_id
        "networking.liqo.io/gateway-resource" = "true"
      }
    }
    spec = {
      publicKey = local.cluster_consumer_public_key
    }
  }
}

# =============================================================================
# GATEWAY CONFIGURATION
# =============================================================================

# Gateway Server on cluster A (when cluster A is the server)
resource "kubernetes_manifest" "gateway_server_consumer" {
  count      = var.gateway_server_cluster == "cluster_consumer" ? 1 : 0
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayServer"
    metadata = {
      name      = "gateway-server"
      namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_provider_id
      }
    }
    spec = {
      endpoint = {
        port        = var.gateway_server_port
        serviceType = "LoadBalancer"
      }
      mtu = 1340
      secretRef = {
        name = kubernetes_secret.wireguard_keys_consumer.metadata.0.name
      }
      serverTemplateRef = {
        apiVersion = "networking.liqo.io/v1beta1"
        kind       = "WgGatewayServerTemplate"
        name       = "wireguard-server"
        namespace  = "liqo"
      }
    }
  }
}

# Gateway Server on cluster B (when cluster B is the server)
resource "kubernetes_manifest" "gateway_server_provider" {
  count      = var.gateway_server_cluster == "cluster_provider" ? 1 : 0
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayServer"
    metadata = {
      name      = "gateway-server"
      namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_consumer_id
      }
    }
    spec = {
      endpoint = {
        port        = var.gateway_server_port
        serviceType = "LoadBalancer"
      }
      mtu = 1340
      secretRef = {
        name = kubernetes_secret.wireguard_keys_provider.metadata.0.name
      }
      serverTemplateRef = {
        apiVersion = "networking.liqo.io/v1beta1"
        kind       = "WgGatewayServerTemplate"
        name       = "wireguard-server"
        namespace  = "liqo"
      }
    }
  }
}

# Gateway Client on cluster B (when cluster A is the server)
resource "kubernetes_manifest" "gateway_client_provider" {
  count      = var.gateway_server_cluster == "cluster_consumer" ? 1 : 0
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayClient"
    metadata = {
      name      = "gateway-client"
      namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_consumer_id
      }
    }
    spec = {
      clientTemplateRef = {
        apiVersion = "networking.liqo.io/v1beta1"
        kind       = "WgGatewayClientTemplate"
        name       = "wireguard-client"
        namespace  = "liqo"
      }
      secretRef = {
        name = kubernetes_secret.wireguard_keys_consumer.metadata.0.name
      }
      endpoint = {
        addresses = [var.gateway_client_server_address]
        port      = var.gateway_server_port
        protocol  = "UDP"
      }
      mtu = 1340
    }
  }
}

# Gateway Client on cluster A (when cluster B is the server)
resource "kubernetes_manifest" "gateway_client_consumer" {
  count      = var.gateway_server_cluster == "cluster_provider" ? 1 : 0
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayClient"
    metadata = {
      name      = "gateway-client"
      namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_provider_id
      }
    }
    spec = {
      clientTemplateRef = {
        apiVersion = "networking.liqo.io/v1beta1"
        kind       = "WgGatewayClientTemplate"
        name       = "wireguard-client"
        namespace  = "liqo"
      }
      secretRef = {
        name = kubernetes_secret.wireguard_keys_consumer.metadata.0.name
      }
      endpoint = {
        addresses = [var.gateway_client_server_address]
        port      = var.gateway_server_port
        protocol  = "UDP"
      }
      mtu = 1340
    }
  }
}
