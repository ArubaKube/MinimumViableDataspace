# =============================================================================
# AUTHENTICATION CONFIGURATION
# =============================================================================

# RoleBinding on provider cluster B to give consumer cluster A permissions
resource "kubernetes_manifest" "role_binding_provider" {
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  manifest = {
    apiVersion = "rbac.authorization.k8s.io/v1"
    kind       = "RoleBinding"
    metadata = {
      name      = "liqo-binding-liqo-remote-controlplane"
      namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_consumer_id
      }
    }
    roleRef = {
      apiGroup = "rbac.authorization.k8s.io"
      kind     = "ClusterRole"
      name     = "liqo-remote-controlplane"
    }
    subjects = [
      {
        apiGroup = "rbac.authorization.k8s.io"
        kind     = "User"
        name     = var.cluster_consumer_auth_user_name
      }
    ]
  }
}

# Tenant CR on provider cluster B to allow consumer A authentication
resource "kubernetes_manifest" "tenant_provider" {
  provider   = kubernetes.cluster_provider
  depends_on = [kubernetes_namespace.tenant_namespace_provider]

  manifest = {
    apiVersion = "authentication.liqo.io/v1beta1"
    kind       = "Tenant"
    metadata = {
      name      = "tenant-${var.cluster_consumer_id}"
      namespace = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_consumer_id
      }
    }
    spec = {
      clusterID       = var.cluster_consumer_id
      authzPolicy     = "TolerateNoHandshake"
      tenantCondition = "Active"
    }
  }
}

# Secret with kubeconfig for cluster A to authenticate to cluster B
resource "kubernetes_secret" "auth_secret" {
  count      = var.cluster_provider_kubeconfig != "" ? 1 : 0
  provider   = kubernetes.cluster_consumer
  depends_on = [kubernetes_namespace.tenant_namespace_consumer]

  metadata {
    name      = "cplane-secret"
    namespace = kubernetes_namespace.tenant_namespace_consumer.metadata.0.name
    labels = {
      "liqo.io/identity-type"     = "ControlPlane"
      "liqo.io/remote-cluster-id" = var.cluster_provider_id
    }
    annotations = {
      "liqo.io/remote-tenant-namespace" = kubernetes_namespace.tenant_namespace_provider.metadata.0.name
    }
  }

  type = "Opaque"

  binary_data = {
    kubeconfig = var.cluster_provider_kubeconfig
  }
}
