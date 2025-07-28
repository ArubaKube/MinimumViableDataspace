terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0"
      configuration_aliases = [kubernetes.cluster_a, kubernetes.cluster_b]
    }
  }
}

# Tenant namespace on cluster A for peering with cluster B
resource "kubernetes_namespace" "tenant_namespace_a" {
  provider = kubernetes.cluster_a

  metadata {
    name = "${var.tenant_namespace_name}-${var.cluster_b_id}"
    labels = {
      "liqo.io/remote-cluster-id" = var.cluster_b_id
      "liqo.io/tenant-namespace"  = "true"
    }
  }
}

# Tenant namespace on cluster B for peering with cluster A
resource "kubernetes_namespace" "tenant_namespace_b" {
  provider = kubernetes.cluster_b

  metadata {
    name = "${var.tenant_namespace_name}-${var.cluster_a_id}"
    labels = {
      "liqo.io/remote-cluster-id" = var.cluster_a_id
      "liqo.io/tenant-namespace"  = "true"
    }
  }
}
