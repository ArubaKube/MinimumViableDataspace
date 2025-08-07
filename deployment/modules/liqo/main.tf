resource "helm_release" "liqo" {
  name       = "liqo"
  repository = "https://helm.liqo.io"
  chart      = "liqo"
  namespace  = "liqo"

  create_namespace = true

  set = concat([
    {
      name  = "discovery.config.clusterID"
      value = var.cluster_id
    },
    {
      name  = "apiServer.address"
      value = var.api_server_address
    },
    {
      name  = "ipam.podCIDR"
      value = var.pod_cidr
    },
    {
      name  = "ipam.serviceCIDR"
      value = var.service_cidr
    },
    {
      name  = "telemetry.enabled"
      value = var.telemetry_enabled
    }
  ], length(var.reserved_subnets) > 0 ? [{
    name  = "ipam.reservedSubnets"
    value = "{${join(",", var.reserved_subnets)}}"
  }] : [])
}
