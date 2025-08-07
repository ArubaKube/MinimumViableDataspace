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

module "liqo-qna" {
  source = "./modules/liqo"

  cluster_id         = "qna"
  api_server_address = "https://176.107.147.90:6443"
  pod_cidr           = "10.42.0.0/16"
  service_cidr       = "10.43.0.0/16"
  reserved_subnets   = []
  telemetry_enabled  = false

  providers = {
    helm = helm.mvd-qna
  }
}

module "liqo-manufacturing" {
  source = "./modules/liqo"

  cluster_id         = "manufacturing"
  api_server_address = "https://176.107.147.153:6443"
  pod_cidr           = "10.42.0.0/16"
  service_cidr       = "10.43.0.0/16"
  reserved_subnets   = []
  telemetry_enabled  = false

  providers = {
    helm = helm.mvd-manufacturing
  }
}

resource "liqo_peer" "cloud-qna" {
  depends_on = [module.liqo-qna, module.liqo-cloud]

  remote_kubeconfig = "/home/ale/MinimumViableDataspace/qna.yaml"

  gw_client_address = "176.107.147.90"
  in_band           = true
}

resource "liqo_peer" "cloud-manufacturing" {
  depends_on = [module.liqo-manufacturing, module.liqo-cloud]

  remote_kubeconfig = "/home/ale/MinimumViableDataspace/manufacturing.yaml"

  gw_client_address = "176.107.147.153"
  in_band           = true
}

resource "liqo_peer" "qna-cloud" {
  depends_on = [liqo_peer.cloud-qna]

  provider = liqo.mvd-qna

  remote_kubeconfig = "/home/ale/MinimumViableDataspace/cloud.kubeconfig"

  gw_client_address = "176.107.147.90"
  in_band           = true
}

resource "liqo_peer" "manufacturing-cloud" {
  depends_on = [liqo_peer.cloud-manufacturing]

  provider = liqo.mvd-manufacturing

  remote_kubeconfig = "/home/ale/MinimumViableDataspace/cloud.kubeconfig"

  gw_client_address = "176.107.147.153"
  in_band           = true
}
