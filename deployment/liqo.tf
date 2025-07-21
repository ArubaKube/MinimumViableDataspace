resource "kubernetes_manifest" "liqo-offloading-ns" {
  depends_on = [ kubernetes_namespace.ns ]

  manifest = {
    apiVersion = "offloading.liqo.io/v1beta1"
    kind       = "NamespaceOffloading"
    metadata = {
      name      = "offloading"
      namespace = kubernetes_namespace.ns.metadata.0.name
    }
    spec = {
      clusterSelector = {
        nodeSelectorTerms = []
      }
      namespaceMappingStrategy = "EnforceSameName"
      podOffloadingStrategy    = "Local"
    }
  }
}

resource "kubernetes_manifest" "liqo-offloading-ns1" {
  depends_on = [ kubernetes_namespace.ns1 ]

  manifest = {
    apiVersion = "offloading.liqo.io/v1beta1"
    kind       = "NamespaceOffloading"
    metadata = {
      name      = "offloading"
      namespace = kubernetes_namespace.ns1.metadata.0.name
    }
    spec = {
      clusterSelector = {
        nodeSelectorTerms = []
      }
      namespaceMappingStrategy = "EnforceSameName"
      podOffloadingStrategy    = "Local"
    }
  }

  provider = kubernetes.cl1
}

resource "kubernetes_manifest" "liqo-offloading-ns2" {
  depends_on = [ kubernetes_namespace.ns2 ]

  manifest = {
    apiVersion = "offloading.liqo.io/v1beta1"
    kind       = "NamespaceOffloading"
    metadata = {
      name      = "offloading"
      namespace = kubernetes_namespace.ns2.metadata.0.name
    }
    spec = {
      clusterSelector = {
        nodeSelectorTerms = []
      }
      namespaceMappingStrategy = "EnforceSameName"
      podOffloadingStrategy    = "Local"
    }
  }

  provider = kubernetes.cl2
}
