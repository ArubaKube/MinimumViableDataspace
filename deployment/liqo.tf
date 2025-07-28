module "liqo-cloud" {
  source = "./modules/liqo"

  cluster_id         = "cloud"
  api_server_address = "https://test-cluster.capi.cloud"
  pod_cidr           = "10.243.0.0/16"
  service_cidr       = "10.95.0.0/16"
  reserved_subnets   = ["10.244.0.0/16", "10.96.0.0/12"]
  telemetry_enabled  = false

  providers = {
    helm = helm
  }
}

# module "liqo-qna" {
#   source = "./modules/liqo"

#   cluster_id         = "qna"
#   api_server_address = "https://176.107.147.90:6443"
#   pod_cidr           = "10.42.0.0/16"
#   service_cidr       = "10.43.0.0/16"
#   reserved_subnets   = []
#   telemetry_enabled  = false

#   providers = {
#     helm = helm.mvd-qna
#   }
# }

# module "liqo-manufacturing" {
#   source = "./modules/liqo"

#   cluster_id         = "manufacturing"
#   api_server_address = "https://176.107.147.153:6443"
#   pod_cidr           = "10.42.0.0/16"
#   service_cidr       = "10.43.0.0/16"
#   reserved_subnets   = []
#   telemetry_enabled  = false

#   providers = {
#     helm = helm.mvd-manufacturing
#   }
# }

module "liqo-peer-cloud-qna" {
  source = "./modules/liqo-peer"

  cluster_consumer_id = "cloud"
  cluster_provider_id = "qna"

  cluster_consumer_pod_cidr = "10.243.0.0/16"
  cluster_provider_pod_cidr = "10.42.0.0/16"

  cluster_consumer_external_cidr = "10.95.0.0/16"
  cluster_provider_external_cidr = "10.43.0.0/16"

  gateway_client_server_address = "176.107.147.90"

  cluster_consumer_auth_user_name = "system:admin"
  cluster_provider_auth_user_name = "kubernetes-admin"

  cluster_consumer_kubeconfig = base64encode(file("~/MinimumViableDataspace/cloud.kubeconfig"))
  cluster_provider_kubeconfig = base64encode(file("~/MinimumViableDataspace/qna.yaml"))

  enable_offloading = true

  providers = {
    kubernetes.cluster_consumer = kubernetes
    kubernetes.cluster_provider = kubernetes.mvd-qna
  }
}

module "liqo-peer-cloud-manufacturing" {
  source = "./modules/liqo-peer"

  cluster_consumer_id = "cloud"
  cluster_provider_id = "manufacturing"

  cluster_consumer_pod_cidr = "10.243.0.0/16"
  cluster_provider_pod_cidr = "10.42.0.0/16"

  cluster_consumer_external_cidr = "10.95.0.0/16"
  cluster_provider_external_cidr = "10.43.0.0/16"

  gateway_client_server_address = "176.107.147.153"

  cluster_consumer_auth_user_name = "system:admin"
  cluster_provider_auth_user_name = "kubernetes-admin"

  cluster_consumer_kubeconfig = base64encode(file("~/MinimumViableDataspace/cloud.kubeconfig"))
  cluster_provider_kubeconfig = base64encode(file("~/MinimumViableDataspace/manufacturing.yaml"))

  enable_offloading = true

  providers = {
    kubernetes.cluster_consumer = kubernetes
    kubernetes.cluster_provider = kubernetes.mvd-manufacturing
  }
}
