variable "cluster_id" {
  type        = string
  description = "The ID of the cluster"
}

variable "api_server_address" {
  type        = string
  description = "The address of the API server"
}

variable "pod_cidr" {
  type        = string
  description = "The pod CIDR of the cluster"
}

variable "service_cidr" {
  type        = string
  description = "The service CIDR of the cluster"
}

variable "reserved_subnets" {
  type        = list(string)
  description = "The reserved subnets of the cluster"
}

variable "telemetry_enabled" {
  type        = bool
  description = "Enable telemetry"
}
