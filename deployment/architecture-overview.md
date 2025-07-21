# MinimumViableDataspace Terraform Deployment Architecture

This document provides an overview of the Terraform modules used in the MinimumViableDataspace deployment, their installation locations, providers, and dependencies.

## Module Overview

| Module | Instance | Cluster | Namespace | Provider | Dependencies |
|--------|----------|---------|-----------|----------|--------------|
| connector | consumer-connector | mvd-cloud | mvd-consumer-ctrl; mvd-consumer-data | kubernetes.controlplane; kubernetes.dataplane | consumer-vault; consumer-postgres; consumer-identityhub |
| connector | provider-qna-connector | mvd-qna | mvd-provider-ctrl; mvd-provider-data-qna | kubernetes.controlplane; kubernetes.dataplane | provider-vault; provider-postgres; provider-identityhub |
| connector | provider-manufacturing-connector | mvd-manufacturing | mvd-provider-ctrl; mvd-provider-data-manufacturing | kubernetes.controlplane; kubernetes.dataplane | provider-vault; provider-postgres; provider-identityhub |
| identity-hub | consumer-identityhub | mvd-origin | mvd-consumer-security | kubernetes | consumer-vault; consumer-postgres |
| identity-hub | provider-identityhub | mvd-origin | mvd-provider-security | kubernetes | provider-vault; provider-postgres |
| vault | consumer-vault | mvd-origin | mvd-consumer-ctrl | kubernetes; helm | - |
| vault | provider-vault | mvd-origin | mvd-provider-ctrl | kubernetes; helm | - |
| vault | issuer-vault | mvd-origin | mvd-issuer | kubernetes; helm | - |
| postgres | consumer-postgres | mvd-origin | mvd-consumer-ctrl | kubernetes | kubernetes_config_map.postgres-initdb-config-consumer |
| postgres | provider-postgres | mvd-origin | mvd-provider-ctrl | kubernetes | kubernetes_config_map.postgres-initdb-config-* |
| postgres | dataspace-issuer-postgres | mvd-origin | mvd-issuer | kubernetes | kubernetes_config_map.issuer-initdb-config |
| catalog-server | provider-catalog-server | mvd-origin | mvd-provider-ctrl | kubernetes | provider-vault; provider-postgres; provider-identityhub |
| issuer | dataspace-issuer | mvd-origin | mvd-issuer | kubernetes | dataspace-issuer-postgres; issuer-vault |

## Kubernetes Namespaces

The deployment uses multiple namespaces to organize and isolate different components:

- **mvd-consumer-ctrl**: Consumer control plane components (connector, vault, postgres)
- **mvd-consumer-security**: Consumer security components (identity hub)
- **mvd-consumer-data**: Consumer data plane components
- **mvd-provider-ctrl**: Provider control plane components (connector, vault, postgres, catalog server)
- **mvd-provider-security**: Provider security components (identity hub)
- **mvd-provider-data-qna**: Provider Q&A data plane components
- **mvd-provider-data-manufacturing**: Provider manufacturing data plane components
- **mvd-issuer**: Issuer components (issuer service, vault, postgres, nginx)

## Kubernetes Providers

The deployment uses three Kubernetes providers:
1. Default provider with config path `${path.root}/mvd-origin`
2. Provider with alias `mvd-qna` with config path `${path.root}/mvd-qna`
3. Provider with alias `mvd-manufacturing` with config path `${path.root}/mvd-manufacturing`

Additionally, a Helm provider is configured with the default Kubernetes config path.

## Module Dependency Graph

```
                                           +------------------+
                                           |  Kubernetes     |
                                           |  Namespaces     |
                                           +--------+--------+
                                                    |
                                                    v
+---------------------+    +---------------+    +---+------------+    +------------------+
| Kubernetes ConfigMaps|<---| Postgres     |<---| Vault          |<---| Identity Hub     |
+---------------------+    | Modules       |    | Modules        |    | Modules          |
                           +-------+-------+    +----------------+    +--------+---------+
                                   ^                    ^                      ^
                                   |                    |                      |
                                   |                    |                      |
                                   |                    |                      |
                           +-------+-------+    +-------+--------+    +--------+---------+
                           | Connector     |<---| Catalog Server |<---| Issuer           |
                           | Modules       |    | Module         |    | Module           |
                           +---------------+    +----------------+    +------------------+
                                                                            |
                                                                            v
                                                                     +------+--------+
                                                                     | Issuer Nginx  |
                                                                     +---------------+
```

## Architecture Details

### Provider Architecture

The provider side of the deployment consists of:
- Two connector instances (provider-qna and provider-manufacturing)
- One identity hub
- One vault instance
- One PostgreSQL database with multiple database instances
- One catalog server

Each connector has its own data plane namespace, while all control plane components share a common namespace.

### Consumer Architecture

The consumer side of the deployment consists of:
- One connector instance
- One identity hub
- One vault instance
- One PostgreSQL database

Similar to the provider side, the connector has its own data plane namespace, while control plane components share a common namespace.

### Issuer Architecture

The issuer component is responsible for issuing credentials and consists of:
- One issuer service
- One vault instance
- One PostgreSQL database
- A Nginx server for serving the DID document

All issuer components are deployed in a dedicated namespace.

## Security Model

The deployment uses a distributed identity model with:
- DIDs (Decentralized Identifiers) for each participant
- Vaults for secure storage of credentials and secrets
- Identity hubs for identity management and token issuance
- STS (Security Token Service) for token-based authentication
- Separate namespaces for security components

## Database Structure

Each component has its own PostgreSQL database:
- Consumer connector: `consumer` database
- Provider QnA connector: `provider_qna` database
- Provider manufacturing connector: `provider_manufacturing` database
- Provider identity hub: `identity` database
- Provider catalog server: `catalog_server` database
- Issuer: `issuer` database with a `membership_attestations` table

## Key Features

1. Multi-participant architecture with consumer and provider roles
2. Separate data planes for different data domains (QnA and manufacturing)
3. Centralized issuer for credential management
4. Decentralized identity with identity hubs
5. Secure vault storage for credentials and secrets
