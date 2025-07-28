# Cluster A Configuration
variable "cluster_consumer_id" {
  type        = string
  description = "The cluster ID of cluster A"
}

variable "cluster_consumer_pod_cidr" {
  type        = string
  description = "The pod CIDR of cluster A"
}

variable "cluster_consumer_external_cidr" {
  type        = string
  description = "The external CIDR of cluster A"
}

variable "cluster_consumer_wireguard_private_key" {
  type        = string
  description = "Base64 encoded Wireguard private key for cluster A (optional - will be auto-generated if empty)"
  default     = ""
  sensitive   = true
}

variable "cluster_consumer_wireguard_public_key" {
  type        = string
  description = "Base64 encoded Wireguard public key for cluster A (optional - will be auto-generated if empty)"
  default     = ""
}

# Cluster B Configuration
variable "cluster_provider_id" {
  type        = string
  description = "The cluster ID of cluster B"
}

variable "cluster_provider_pod_cidr" {
  type        = string
  description = "The pod CIDR of cluster B"
}

variable "cluster_provider_external_cidr" {
  type        = string
  description = "The external CIDR of cluster B"
}

variable "cluster_provider_wireguard_private_key" {
  type        = string
  description = "Base64 encoded Wireguard private key for cluster B (optional - will be auto-generated if empty)"
  default     = ""
  sensitive   = true
}

variable "cluster_provider_wireguard_public_key" {
  type        = string
  description = "Base64 encoded Wireguard public key for cluster B (optional - will be auto-generated if empty)"
  default     = ""
}

# Gateway Configuration
variable "gateway_server_cluster" {
  type        = string
  description = "Which cluster acts as the gateway server ('cluster_consumer' or 'cluster_provider')"
  default     = "cluster_provider"
  validation {
    condition     = contains(["cluster_consumer", "cluster_provider"], var.gateway_server_cluster)
    error_message = "gateway_server_cluster must be either 'cluster_consumer' or 'cluster_provider'."
  }
}

variable "gateway_client_server_address" {
  type        = string
  description = "The server address for the gateway client"
  default     = ""
}

variable "gateway_server_port" {
  type        = number
  description = "The port of the gateway server"
  default     = 51840
}

variable "mtu" {
  type        = number
  description = "MTU for the Wireguard connection"
  default     = 1340
}

# Authentication Configuration
variable "cluster_consumer_auth_user_name" {
  type        = string
  description = "Common Name (CN) of the certificate used by cluster A for authentication"
  default     = "liqo-cluster-a"
}

variable "cluster_provider_auth_user_name" {
  type        = string
  description = "Common Name (CN) of the certificate used by cluster B for authentication"
  default     = "liqo-cluster-b"
}

variable "cluster_consumer_kubeconfig" {
  type        = string
  description = "Base64 encoded kubeconfig for cluster A (used by cluster B to authenticate)"
  default     = ""
  sensitive   = true
}

variable "cluster_provider_kubeconfig" {
  type        = string
  description = "Base64 encoded kubeconfig for cluster B (used by cluster A to authenticate)"
  default     = ""
  sensitive   = true
}

# Offloading Configuration
variable "enable_offloading" {
  type        = bool
  description = "Whether to enable resource offloading between clusters"
  default     = false
}

variable "cluster_consumer_request_cpu" {
  type        = string
  description = "CPU resources requested by cluster A from cluster B"
  default     = "4"
}

variable "cluster_consumer_request_memory" {
  type        = string
  description = "Memory resources requested by cluster A from cluster B"
  default     = "8Gi"
}

variable "cluster_provider_request_cpu" {
  type        = string
  description = "CPU resources requested by cluster B from cluster A"
  default     = "4"
}

variable "cluster_provider_request_memory" {
  type        = string
  description = "Memory resources requested by cluster B from cluster A"
  default     = "8Gi"
}

variable "cluster_consumer_offloaded_namespaces" {
  type        = list(string)
  description = "List of namespaces on cluster A to enable for offloading"
  default     = []
}

variable "cluster_provider_offloaded_namespaces" {
  type        = list(string)
  description = "List of namespaces on cluster B to enable for offloading"
  default     = []
}

variable "namespace_mapping_strategy" {
  type        = string
  description = "Strategy for mapping namespaces across clusters"
  default     = "DefaultName"
  validation {
    condition     = contains(["DefaultName", "EnforceSameName"], var.namespace_mapping_strategy)
    error_message = "namespace_mapping_strategy must be either 'DefaultName' or 'EnforceSameName'."
  }
}

variable "pod_offloading_strategy" {
  type        = string
  description = "Strategy for pod offloading"
  default     = "LocalAndRemote"
  validation {
    condition     = contains(["Local", "Remote", "LocalAndRemote"], var.pod_offloading_strategy)
    error_message = "pod_offloading_strategy must be one of 'Local', 'Remote', or 'LocalAndRemote'."
  }
}

# Namespace Configuration
variable "tenant_namespace_name" {
  type        = string
  description = "Name of the tenant namespace for this peering"
  default     = "liqo-tenant"
}
