# Basic Configuration
variable "local_kubeconfig_path" {
  type        = string
  description = "Path to the kubeconfig for the local cluster"
}

variable "remote_kubeconfig_path" {
  type        = string
  description = "Path to the kubeconfig for the remote cluster"
}

# Authentication
variable "in_band" {
  type        = bool
  description = "Enable in-band peering"
  default     = false
}

# Gateway Configuration
variable "gw_client_address" {
  type        = string
  description = "Address of the gateway client"
  default     = ""
}

variable "gw_client_port" {
  type        = number
  description = "Port used by the gateway client to connect to the gateway server"
  default     = null
}

variable "gw_server_service_type" {
  type        = string
  description = "Service type of the Gateway Server service (LoadBalancer, NodePort, ClusterIP)"
  default     = "LoadBalancer"
  validation {
    condition     = contains(["LoadBalancer", "NodePort", "ClusterIP"], var.gw_server_service_type)
    error_message = "Gateway server service type must be one of: LoadBalancer, NodePort, ClusterIP."
  }
}

variable "gw_server_service_port" {
  type        = number
  description = "Port of the Gateway Server service"
  default     = 51840
}

variable "gw_server_service_nodeport" {
  type        = number
  description = "Force the NodePort of the Gateway Server service"
  default     = null
}

variable "gw_server_service_loadbalancerip" {
  type        = string
  description = "IP of the LoadBalancer for the Gateway Server service"
  default     = ""
}

variable "gw_server_service_location" {
  type        = string
  description = "Location of the service to expose the Gateway Server (Consumer or Provider)"
  default     = "Provider"
  validation {
    condition     = contains(["Consumer", "Provider"], var.gw_server_service_location)
    error_message = "Gateway server service location must be either Consumer or Provider."
  }
}

variable "mtu" {
  type        = number
  description = "MTU of the Gateway server and client"
  default     = 1340
}

# Resource Configuration
variable "cpu" {
  type        = string
  description = "The amount of CPU requested for the VirtualNode"
  default     = ""
}

variable "memory" {
  type        = string
  description = "The amount of memory requested for the VirtualNode"
  default     = ""
}

variable "pods" {
  type        = string
  description = "The amount of pods requested for the VirtualNode"
  default     = ""
}

# Feature Controls
variable "create_resource_slice" {
  type        = bool
  description = "Create a ResourceSlice for the peering"
  default     = true
}

variable "create_virtual_node" {
  type        = bool
  description = "Create a VirtualNode for the peering"
  default     = true
}

variable "networking_disabled" {
  type        = bool
  description = "Disable networking between the two clusters"
  default     = false
}

variable "resource_slice_class" {
  type        = string
  description = "The class of the ResourceSlice"
  default     = "default"
}

# Kubeconfig Context/Cluster/User Configuration
variable "cluster" {
  type        = string
  description = "The name of the kubeconfig cluster to use (local)"
  default     = ""
}

variable "context" {
  type        = string
  description = "The name of the kubeconfig context to use (local)"
  default     = ""
}

variable "user" {
  type        = string
  description = "The name of the kubeconfig user to use (local)"
  default     = ""
}

variable "remote_cluster" {
  type        = string
  description = "The name of the kubeconfig cluster to use (remote)"
  default     = ""
}

variable "remote_context" {
  type        = string
  description = "The name of the kubeconfig context to use (remote)"
  default     = ""
}

variable "remote_user" {
  type        = string
  description = "The name of the kubeconfig user to use (remote)"
  default     = ""
}

# Namespace Configuration
variable "namespace" {
  type        = string
  description = "The namespace where Liqo is installed (local)"
  default     = "liqo"
}

variable "remote_namespace" {
  type        = string
  description = "The namespace where Liqo is installed (remote)"
  default     = "liqo"
}

# Additional Configuration
variable "proxy_url" {
  type        = string
  description = "The URL of the proxy to use for communication with the remote cluster"
  default     = ""
}

variable "timeout" {
  type        = string
  description = "Timeout for peering completion"
  default     = "10m0s"
}

variable "skip_validation" {
  type        = bool
  description = "Skip the validation"
  default     = false
}

variable "verbose" {
  type        = bool
  description = "Enable verbose logs"
  default     = false
}

variable "skip_confirm" {
  type        = bool
  description = "Skip the confirmation prompt (suggested for automation)"
  default     = true
}
