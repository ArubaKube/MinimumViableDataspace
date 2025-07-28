# =============================================================================
# OFFLOADING CONFIGURATION
# =============================================================================

# ResourceSlice on cluster consumer requesting resources from cluster provider
resource "kubernetes_manifest" "resource_slice" {
  count      = var.enable_offloading ? 1 : 0
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  manifest = {
    apiVersion = "authentication.liqo.io/v1beta1"
    kind       = "ResourceSlice"
    metadata = {
      name      = "resourceslice-${var.cluster_provider_id}"
      namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_provider_id
        "liqo.io/remoteID"          = var.cluster_provider_id
        "liqo.io/replication"       = "true"
      }
      annotations = {
        "liqo.io/create-virtual-node" = "true"
      }
    }
    spec = {
      class             = "default"
      providerClusterID = var.cluster_provider_id
      resources = {
        cpu    = var.cluster_consumer_request_cpu
        memory = var.cluster_consumer_request_memory
      }
    }
  }
}
