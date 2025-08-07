#
#  Copyright (c) 2024 Metaform Systems, Inc.
#
#  This program and the accompanying materials are made available under the
#  terms of the Apache License, Version 2.0 which is available at
#  https://www.apache.org/licenses/LICENSE-2.0
#
#  SPDX-License-Identifier: Apache-2.0
#
#  Contributors:
#       Metaform Systems, Inc. - initial API and implementation
#


# This file deploys all the components needed for the provider side of the scenario,
# i.e. a catalog server ("bob"), two connectors ("ted" and "carol") as well as one identityhub and one vault

# first provider connector "provider-qna"
module "provider-qna-connector" {
  depends_on = [
    liqo_peer.cloud-qna,
    liqo_offload.provider-data-qna,
  ]

  source            = "./modules/connector"
  humanReadableName = "provider-qna"
  participantId     = var.provider-did
  database = {
    user     = "qna"
    password = "provider-qna"
    url      = "jdbc:postgresql://${module.provider-postgres.database-url}/provider_qna"
  }
  namespace           = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  namespace-dataplane = kubernetes_namespace.ns-provider-data-qna.metadata.0.name
  vault-url           = "http://provider-vault.${kubernetes_namespace.ns-provider-ctrl.metadata.0.name}.svc.cluster.local:8200"
  sts-token-url       = "${module.provider-identityhub.sts-token-url}/token"
  useSVE              = var.useSVE

  providers = {
    kubernetes.controlplane = kubernetes
    kubernetes.dataplane    = kubernetes
  }
}

# Second provider connector "provider-manufacturing"
module "provider-manufacturing-connector" {
  depends_on = [
    liqo_peer.cloud-manufacturing,
    liqo_offload.provider-data-manufac,
  ]

  source            = "./modules/connector"
  humanReadableName = "provider-manufacturing"
  participantId     = var.provider-did
  database = {
    user     = "manufacturing"
    password = "provider-manufacturing"
    url      = "jdbc:postgresql://${module.provider-postgres.database-url}/provider_manufacturing"
  }
  namespace           = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  namespace-dataplane = kubernetes_namespace.ns-provider-data-manufac.metadata.0.name
  vault-url           = "http://provider-vault.${kubernetes_namespace.ns-provider-ctrl.metadata.0.name}.svc.cluster.local:8200"
  sts-token-url       = "${module.provider-identityhub.sts-token-url}/token"
  useSVE              = var.useSVE

  providers = {
    kubernetes.controlplane = kubernetes
    kubernetes.dataplane    = kubernetes
  }
}

module "provider-identityhub" {
  depends_on        = [module.provider-vault, liqo_peer.cloud-manufacturing]
  source            = "./modules/identity-hub"
  credentials-dir   = dirname("./assets/credentials/k8s/provider/")
  humanReadableName = "provider-identityhub"
  # must be named "provider-identityhub" until we regenerate DIDs and credentials
  participantId = var.provider-did
  vault-url     = "http://provider-vault.${kubernetes_namespace.ns-provider-ctrl.metadata.0.name}.svc.cluster.local:8200"
  service-name  = "provider"
  namespace     = kubernetes_namespace.ns-provider-security.metadata.0.name

  database = {
    user     = "identity"
    password = "identity"
    url      = "jdbc:postgresql://${module.provider-postgres.database-url}/identity"
  }
  useSVE = var.useSVE
}

# Catalog server runtime
module "provider-catalog-server" {
  depends_on = [module.provider-vault, liqo_peer.cloud-manufacturing]

  source            = "./modules/catalog-server"
  humanReadableName = "provider-catalog-server"
  participantId     = var.provider-did
  namespace         = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  vault-url         = "http://provider-vault.${kubernetes_namespace.ns-provider-ctrl.metadata.0.name}.svc.cluster.local:8200"
  sts-token-url     = "${module.provider-identityhub.sts-token-url}/token"

  database = {
    user     = "catalog_server"
    password = "catalog_server"
    url      = "jdbc:postgresql://${module.provider-postgres.database-url}/catalog_server"
  }
  useSVE = var.useSVE
}

module "provider-vault" {
  source            = "./modules/vault"
  humanReadableName = "provider-vault"
  namespace         = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
}

# Postgres database for the consumer
module "provider-postgres" {
  depends_on    = [kubernetes_config_map.postgres-initdb-config-cs]
  source        = "./modules/postgres"
  instance-name = "provider"
  init-sql-configs = [
    kubernetes_config_map.postgres-initdb-config-cs.metadata[0].name,
    kubernetes_config_map.postgres-initdb-config-pqna.metadata[0].name,
    kubernetes_config_map.postgres-initdb-config-pm.metadata[0].name,
    kubernetes_config_map.postgres-initdb-config-ih.metadata[0].name,
  ]
  namespace = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
}

resource "kubernetes_config_map" "postgres-initdb-config-cs" {
  metadata {
    name      = "cs-initdb-config"
    namespace = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  }
  data = {
    "cs-initdb-config.sql" = <<-EOT
        CREATE USER catalog_server WITH ENCRYPTED PASSWORD 'catalog_server' SUPERUSER;
        CREATE DATABASE catalog_server;
        \c catalog_server

      EOT
  }
}

resource "kubernetes_config_map" "postgres-initdb-config-pqna" {
  metadata {
    name      = "provider-qna-initdb-config"
    namespace = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  }
  data = {
    "provider-qna-initdb-config.sql" = <<-EOT
        CREATE USER qna WITH ENCRYPTED PASSWORD 'provider-qna' SUPERUSER;
        CREATE DATABASE provider_qna;
        \c provider_qna

      EOT
  }
}

resource "kubernetes_config_map" "postgres-initdb-config-pm" {
  metadata {
    name      = "provider-manufacturing-initdb-config"
    namespace = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  }
  data = {
    "provider-manufacturing-initdb-config.sql" = <<-EOT
        CREATE USER manufacturing WITH ENCRYPTED PASSWORD 'provider-manufacturing' SUPERUSER;
        CREATE DATABASE provider_manufacturing;
        \c provider_manufacturing

      EOT
  }
}

resource "kubernetes_config_map" "postgres-initdb-config-ih" {
  metadata {
    name      = "ih-initdb-config"
    namespace = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  }
  data = {
    "ih-initdb-config.sql" = <<-EOT
        CREATE USER identity WITH ENCRYPTED PASSWORD 'identity' SUPERUSER;
        CREATE DATABASE identity;
        \c identity
      EOT
  }
}

resource "kubernetes_namespace" "ns-provider-ctrl" {
  depends_on = [liqo_peer.cloud-manufacturing]

  metadata {
    name = "mvd-provider-ctrl"
  }
}

resource "liqo_offload" "provider-ctrl" {
  depends_on = [kubernetes_namespace.ns-provider-ctrl]

  namespace                  = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
  pod_offloading_strategy    = "Local"
  namespace_mapping_strategy = "EnforceSameName"
}

# resource "kubernetes_manifest" "liqo-offloading-provider-ctrl" {
#   depends_on = [kubernetes_namespace.ns-provider-ctrl]

#   manifest = {
#     apiVersion = "offloading.liqo.io/v1beta1"
#     kind       = "NamespaceOffloading"
#     metadata = {
#       name      = "offloading"
#       namespace = kubernetes_namespace.ns-provider-ctrl.metadata.0.name
#     }
#     spec = {
#       clusterSelector = {
#         nodeSelectorTerms = []
#       }
#       namespaceMappingStrategy = "EnforceSameName"
#       podOffloadingStrategy    = "Local"
#     }
#   }
# }

resource "kubernetes_namespace" "ns-provider-security" {
  depends_on = [liqo_peer.cloud-manufacturing]

  metadata {
    name = "mvd-provider-security"
  }
}

resource "liqo_offload" "provider-security" {
  depends_on = [kubernetes_namespace.ns-provider-security]

  namespace                  = kubernetes_namespace.ns-provider-security.metadata.0.name
  pod_offloading_strategy    = "Local"
  namespace_mapping_strategy = "EnforceSameName"
}

# resource "kubernetes_manifest" "liqo-offloading-provider-security" {
#   depends_on = [kubernetes_namespace.ns-provider-security]

#   manifest = {
#     apiVersion = "offloading.liqo.io/v1beta1"
#     kind       = "NamespaceOffloading"
#     metadata = {
#       name      = "offloading"
#       namespace = kubernetes_namespace.ns-provider-security.metadata.0.name
#     }
#     spec = {
#       clusterSelector = {
#         nodeSelectorTerms = []
#       }
#       namespaceMappingStrategy = "EnforceSameName"
#       podOffloadingStrategy    = "Local"
#     }
#   }
# }

resource "kubernetes_namespace" "ns-provider-data-manufac" {
  depends_on = [liqo_peer.cloud-manufacturing]

  metadata {
    name = "mvd-provider-data-manufacturing"
  }
  provider = kubernetes
}

resource "liqo_offload" "provider-data-manufac" {
  depends_on = [kubernetes_namespace.ns-provider-data-manufac]
  provider   = liqo

  namespace                  = kubernetes_namespace.ns-provider-data-manufac.metadata.0.name
  pod_offloading_strategy    = "Remote"
  namespace_mapping_strategy = "EnforceSameName"

  cluster_selector_terms = [
    {
      match_expressions = [
        {
          key      = "liqo.io/remote-cluster-id"
          operator = "In"
          values   = ["manufacturing"]
        },
      ]
    }
  ]
}

# resource "kubernetes_manifest" "liqo-offloading-provider-data-manufac" {
#   depends_on = [kubernetes_namespace.ns-provider-data-manufac]
#   provider   = kubernetes.mvd-manufacturing

#   manifest = {
#     apiVersion = "offloading.liqo.io/v1beta1"
#     kind       = "NamespaceOffloading"
#     metadata = {
#       name      = "offloading"
#       namespace = kubernetes_namespace.ns-provider-data-manufac.metadata.0.name
#     }
#     spec = {
#       clusterSelector = {
#         nodeSelectorTerms = []
#       }
#       namespaceMappingStrategy = "EnforceSameName"
#       podOffloadingStrategy    = "Local"
#     }
#   }
# }

resource "kubernetes_namespace" "ns-provider-data-qna" {
  depends_on = [liqo_peer.cloud-manufacturing]

  metadata {
    name = "mvd-provider-data-qna"
  }
  provider = kubernetes
}

resource "liqo_offload" "provider-data-qna" {
  depends_on = [kubernetes_namespace.ns-provider-data-qna]
  provider   = liqo

  namespace                  = kubernetes_namespace.ns-provider-data-qna.metadata.0.name
  pod_offloading_strategy    = "Remote"
  namespace_mapping_strategy = "EnforceSameName"

  cluster_selector_terms = [
    {
      match_expressions = [
        {
          key      = "liqo.io/remote-cluster-id"
          operator = "In"
          values   = ["qna"]
        },
      ]
    }
  ]
}

# resource "kubernetes_manifest" "liqo-offloading-provider-data-qna" {
#   depends_on = [kubernetes_namespace.ns-provider-data-qna]
#   provider   = kubernetes.mvd-qna

#   manifest = {
#     apiVersion = "offloading.liqo.io/v1beta1"
#     kind       = "NamespaceOffloading"
#     metadata = {
#       name      = "offloading"
#       namespace = kubernetes_namespace.ns-provider-data-qna.metadata.0.name
#     }
#     spec = {
#       clusterSelector = {
#         nodeSelectorTerms = []
#       }
#       namespaceMappingStrategy = "EnforceSameName"
#       podOffloadingStrategy    = "Local"
#     }
#   }
# }
