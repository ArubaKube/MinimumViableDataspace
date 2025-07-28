# =============================================================================
# AUTHENTICATION CONFIGURATION
# =============================================================================

# RoleBinding on provider cluster to give consumer cluster permissions
resource "kubernetes_manifest" "role_binding_provider_a" {
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "rbac.authorization.k8s.io/v1"
    kind       = "RoleBinding"
    metadata = {
      name      = "liqo-binding-liqo-remote-controlplane"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_b_id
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
        name     = var.cluster_b_auth_user_name
      }
    ]
  }
}

# Tenant CR on provider cluster to allow consumer authentication
resource "kubernetes_manifest" "tenant_provider_a" {
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  manifest = {
    apiVersion = "authentication.liqo.io/v1beta1"
    kind       = "Tenant"
    metadata = {
      name      = "tenant-${var.cluster_b_id}"
      namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_b_id
      }
    }
    spec = {
      clusterID       = var.cluster_b_id
      authzPolicy     = "TolerateNoHandshake"
      tenantCondition = "Active"
    }
  }
}

# RoleBinding on provider cluster B to give consumer cluster A permissions
resource "kubernetes_manifest" "role_binding_provider_b" {
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "rbac.authorization.k8s.io/v1"
    kind       = "RoleBinding"
    metadata = {
      name      = "liqo-binding-liqo-remote-controlplane"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_a_id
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
        name     = var.cluster_a_auth_user_name
      }
    ]
  }
}

# Tenant CR on provider cluster B to allow consumer A authentication
resource "kubernetes_manifest" "tenant_provider_b" {
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  manifest = {
    apiVersion = "authentication.liqo.io/v1beta1"
    kind       = "Tenant"
    metadata = {
      name      = "tenant-${var.cluster_a_id}"
      namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
      labels = {
        "liqo.io/remote-cluster-id" = var.cluster_a_id
      }
    }
    spec = {
      clusterID       = var.cluster_a_id
      authzPolicy     = "TolerateNoHandshake"
      tenantCondition = "Active"
    }
  }
}

# Secret with kubeconfig for cluster A to authenticate to cluster B
resource "kubernetes_secret" "auth_secret_a_to_b" {
  count      = var.cluster_b_kubeconfig != "" ? 1 : 0
  provider   = kubernetes.cluster_a
  depends_on = [kubernetes_namespace.tenant_namespace_a]

  metadata {
    name      = "cplane-secret"
    namespace = kubernetes_namespace.tenant_namespace_a.metadata.0.name
    labels = {
      "liqo.io/identity-type"     = "ControlPlane"
      "liqo.io/remote-cluster-id" = var.cluster_b_id
    }
    annotations = {
      "liqo.io/remote-tenant-namespace" = kubernetes_namespace.tenant_namespace_b.metadata.0.name
    }
  }

  type = "Opaque"

  data = {
    kubeconfig = var.cluster_b_kubeconfig
  }
}

# Secret with kubeconfig for cluster B to authenticate to cluster A
resource "kubernetes_secret" "auth_secret_b_to_a" {
  count      = var.cluster_a_kubeconfig != "" ? 1 : 0
  provider   = kubernetes.cluster_b
  depends_on = [kubernetes_namespace.tenant_namespace_b]

  metadata {
    name      = "cplane-secret"
    namespace = kubernetes_namespace.tenant_namespace_b.metadata.0.name
    labels = {
      "liqo.io/identity-type"     = "ControlPlane"
      "liqo.io/remote-cluster-id" = var.cluster_a_id
    }
    annotations = {
      "liqo.io/remote-tenant-namespace" = kubernetes_namespace.tenant_namespace_a.metadata.0.name
    }
  }

  type = "Opaque"

  data = {
    kubeconfig = var.cluster_a_kubeconfig
  }
}
