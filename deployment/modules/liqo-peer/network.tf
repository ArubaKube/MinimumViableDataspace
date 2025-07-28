# =============================================================================
# CLUSTER A RESOURCES (with cluster B as the remote peer)
# =============================================================================

# Configuration CR on cluster A with cluster B's network information
resource "kubernetes_manifest" "configuration_a" {
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "Configuration"
    metadata = {
      name      = "configuration"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_b_id
      }
    }
    spec = {
      remote = {
        cidr = {
          external = [var.cluster_b_external_cidr]
          pod      = [var.cluster_b_pod_cidr]
        }
      }
    }
  }
}

# Secret containing cluster A's Wireguard key pair
resource "kubernetes_secret" "wireguard_keys_a" {
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  metadata {
    name      = "gw-keys"
    namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
    labels = {
      "liqo.io/remote-cluster-id"        = var.cluster_b_id
      "networking.liqo.io/gateway-resource" = "true"
    }
  }

  type = "Opaque"

  binary_data = {
    privateKey = local.cluster_a_private_key
    publicKey  = local.cluster_a_public_key
  }
}

# PublicKey CR on cluster A containing cluster B's Wireguard public key
resource "kubernetes_manifest" "remote_public_key_a" {
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "PublicKey"
    metadata = {
      name      = "gw-publickey"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id"        = var.cluster_b_id
        "networking.liqo.io/gateway-resource" = "true"
      }
    }
    spec = {
      publicKey = local.cluster_b_public_key
    }
  }
}

# =============================================================================
# CLUSTER B RESOURCES (with cluster A as the remote peer)
# =============================================================================

# Configuration CR on cluster B with cluster A's network information
resource "kubernetes_manifest" "configuration_b" {
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "Configuration"
    metadata = {
      name      = "configuration"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_a_id
      }
    }
    spec = {
      remote = {
        cidr = {
          external = [var.cluster_a_external_cidr]
          pod      = [var.cluster_a_pod_cidr]
        }
      }
    }
  }
}

# Secret containing cluster B's Wireguard key pair
resource "kubernetes_secret" "wireguard_keys_b" {
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  metadata {
    name      = "gw-keys"
    namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
    labels = {
      "liqo.io/remote-cluster-id"        = var.cluster_a_id
      "networking.liqo.io/gateway-resource" = "true"
    }
  }

  type = "Opaque"

  binary_data = {
    privateKey = local.cluster_b_private_key
    publicKey  = local.cluster_b_public_key
  }
}

# PublicKey CR on cluster B containing cluster A's Wireguard public key
resource "kubernetes_manifest" "remote_public_key_b" {
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "PublicKey"
    metadata = {
      name      = "gw-publickey"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id"        = var.cluster_a_id
        "networking.liqo.io/gateway-resource" = "true"
      }
    }
    spec = {
      publicKey = local.cluster_a_public_key
    }
  }
}

# =============================================================================
# GATEWAY CONFIGURATION
# =============================================================================

# Gateway Server on cluster A (when cluster A is the server)
resource "kubernetes_manifest" "gateway_server_a" {
  count      = var.gateway_server_cluster == "cluster_a" ? 1 : 0
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayServer"
    metadata = {
      name      = "gateway-server"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_b_id
      }
    }
    spec = {
      endpoint = {
        port        = var.gateway_server_port
        serviceType = "LoadBalancer"
      }
      mtu = 1340
      secretRef = {
        name = kubernetes_secret.wireguard_keys_a.metadata.0.name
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
resource "kubernetes_manifest" "gateway_server_b" {
  count      = var.gateway_server_cluster == "cluster_b" ? 1 : 0
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayServer"
    metadata = {
      name      = "gateway-server"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_a_id
      }
    }
    spec = {
      endpoint = {
        port        = var.gateway_server_port
        serviceType = "LoadBalancer"
      }
      mtu = 1340
      secretRef = {
        name = kubernetes_secret.wireguard_keys_b.metadata.0.name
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
resource "kubernetes_manifest" "gateway_client_b" {
  count      = var.gateway_server_cluster == "cluster_a" ? 1 : 0
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayClient"
    metadata = {
      name      = "gateway-client"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_a_id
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
        name = kubernetes_secret.wireguard_keys_b.metadata.0.name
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
resource "kubernetes_manifest" "gateway_client_a" {
  count      = var.gateway_server_cluster == "cluster_b" ? 1 : 0
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "networking.liqo.io/v1beta1"
    kind       = "GatewayClient"
    metadata = {
      name      = "gateway-client"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_b_id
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
        name = kubernetes_secret.wireguard_keys_a.metadata.0.name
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
