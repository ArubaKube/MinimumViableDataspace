# =============================================================================
# OFFLOADING CONFIGURATION
# =============================================================================

# ResourceSlice on cluster A requesting resources from cluster B
resource "kubernetes_manifest" "resource_slice_a_to_b" {
  count      = var.enable_offloading ? 1 : 0
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "authentication.liqo.io/v1beta1"
    kind       = "ResourceSlice"
    metadata = {
      name      = "resourceslice-${var.cluster_b_id}"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_b_id
        "liqo.io/remoteID"          = var.cluster_b_id
        "liqo.io/replication"       = "true"
      }
      annotations = {
        "liqo.io/create-virtual-node" = "true"
      }
    }
    spec = {
      class             = "default"
      providerClusterID = var.cluster_b_id
      resources = {
        cpu    = var.cluster_a_request_cpu
        memory = var.cluster_a_request_memory
      }
    }
  }
}

# ResourceSlice on cluster B requesting resources from cluster A
resource "kubernetes_manifest" "resource_slice_b_to_a" {
  count      = var.enable_offloading ? 1 : 0
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "authentication.liqo.io/v1beta1"
    kind       = "ResourceSlice"
    metadata = {
      name      = "resourceslice-${var.cluster_a_id}"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_a_id
        "liqo.io/remoteID"          = var.cluster_a_id
        "liqo.io/replication"       = "true"
      }
      annotations = {
        "liqo.io/create-virtual-node" = "true"
      }
    }
    spec = {
      class             = "default"
      providerClusterID = var.cluster_a_id
      resources = {
        cpu    = var.cluster_b_request_cpu
        memory = var.cluster_b_request_memory
      }
    }
  }
}

# NamespaceOffloading for specified namespaces on cluster A
resource "kubernetes_manifest" "namespace_offloading_a" {
  for_each = var.enable_offloading ? toset(var.cluster_a_offloaded_namespaces) : toset([])
  provider = kubernetes.cluster_a

  manifest = {
    apiVersion = "offloading.liqo.io/v1beta1"
    kind       = "NamespaceOffloading"
    metadata = {
      name      = "offloading"
      namespace = each.value
    }
    spec = {
      clusterSelector = {
        nodeSelectorTerms = []
      }
      namespaceMappingStrategy = var.namespace_mapping_strategy
      podOffloadingStrategy    = var.pod_offloading_strategy
    }
  }
}

# NamespaceOffloading for specified namespaces on cluster B
resource "kubernetes_manifest" "namespace_offloading_b" {
  for_each = var.enable_offloading ? toset(var.cluster_b_offloaded_namespaces) : toset([])
  provider = kubernetes.cluster_b

  manifest = {
    apiVersion = "offloading.liqo.io/v1beta1"
    kind       = "NamespaceOffloading"
    metadata = {
      name      = "offloading"
      namespace = each.value
    }
    spec = {
      clusterSelector = {
        nodeSelectorTerms = []
      }
      namespaceMappingStrategy = var.namespace_mapping_strategy
      podOffloadingStrategy    = var.pod_offloading_strategy
    }
  }
}
