terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0"
      configuration_aliases = [kubernetes.cluster_consumer, kubernetes.cluster_provider]
    }
  }
}

# Tenant namespace on cluster A for peering with cluster B
resource "kubernetes_namespace" "tenant_namespace_consumer" {
  provider = kubernetes.cluster_consumer

  metadata {
    name = "${var.tenant_namespace_name}-${var.cluster_provider_id}"
    labels = {
      "liqo.io/remote-cluster-id" = var.cluster_provider_id
      "liqo.io/tenant-namespace"  = "true"
    }
  }
}

# Tenant namespace on cluster B for peering with cluster A
resource "kubernetes_namespace" "tenant_namespace_provider" {
  provider = kubernetes.cluster_provider

  metadata {
    name = "${var.tenant_namespace_name}-${var.cluster_consumer_id}"
    labels = {
      "liqo.io/remote-cluster-id" = var.cluster_consumer_id
      "liqo.io/tenant-namespace"  = "true"
    }
  }
}
