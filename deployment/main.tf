#
#  Copyright (c) 2023 Contributors to the Eclipse Foundation
#
#  See the NOTICE file(s) distributed with this work for additional
#  information regarding copyright ownership.
#
#  This program and the accompanying materials are made available under the
#  terms of the Apache License, Version 2.0 which is available at
#  https://www.apache.org/licenses/LICENSE-2.0
#
#  Unless required by applicable law or agreed to in writing, software
#  distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
#  WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
#  License for the specific language governing permissions and limitations
#  under the License.
#
#  SPDX-License-Identifier: Apache-2.0
#

terraform {
  required_providers {
    // for generating passwords, clientsecrets etc.
    random = {
      source = "hashicorp/random"
    }

    kubernetes = {
      source = "hashicorp/kubernetes"
    }
    helm = {
      // used for Hashicorp Vault
      source = "hashicorp/helm"
    }

    liqo = {
      source = "liqo-provider/liqo/liqo"
    }
  }
}

provider "kubernetes" {
  config_path = "~/MinimumViableDataspace/cloud.kubeconfig"
}

provider "kubernetes" {
  config_path = "~/MinimumViableDataspace/qna.yaml"

  alias = "mvd-qna"
}

provider "kubernetes" {
  config_path = "~/MinimumViableDataspace/manufacturing.yaml"

  alias = "mvd-manufacturing"
}

provider "helm" {
  kubernetes = {
    config_path = "~/MinimumViableDataspace/cloud.kubeconfig"
  }
}

provider "helm" {
  kubernetes = {
    config_path = "~/MinimumViableDataspace/qna.yaml"
  }

  alias = "mvd-qna"
}

provider "helm" {
  kubernetes = {
    config_path = "~/MinimumViableDataspace/manufacturing.yaml"
  }

  alias = "mvd-manufacturing"
}

resource "kubernetes_namespace" "ns-issuer" {
  metadata {
    name = "mvd-issuer"
  }
}

provider "liqo" {
  kubernetes = {
    config_path = "/home/ale/MinimumViableDataspace/cloud.kubeconfig"
  }
}

provider "liqo" {
  kubernetes = {
    config_path = "/home/ale/MinimumViableDataspace/qna.yaml"
  }

  alias = "mvd-qna"
}

provider "liqo" {
  kubernetes = {
    config_path = "/home/ale/MinimumViableDataspace/manufacturing.yaml"
  }

  alias = "mvd-manufacturing"
}
