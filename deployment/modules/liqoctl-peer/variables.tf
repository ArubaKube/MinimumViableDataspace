variable "local_kubeconfig_path" {
  type        = string
  description = "Path to the kubeconfig for the local cluster"
}

variable "remote_kubeconfig_path" {
  type        = string
  description = "Path to the kubeconfig for the remote cluster"
}

variable "in_band" {
  type        = bool
  description = "Enable in-band peering"
  default     = false
}

variable "gw_client_address" {
  type        = string
  description = "Address of the gateway client"
  default     = ""
}
