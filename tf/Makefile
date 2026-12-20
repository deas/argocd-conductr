# Copyright 2019 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Please note that this file was generated from [terraform-google-module-template](https://github.com/terraform-google-modules/terraform-google-module-template).
# Please make sure to contribute relevant changes upstream!

# Make will use bash instead of sh
SHELL := /usr/bin/env bash

DOCKER_TAG_VERSION_DEVELOPER_TOOLS := 1.22
DOCKER_IMAGE_DEVELOPER_TOOLS := cft/developer-tools
REGISTRY_URL := gcr.io/cloud-foundation-cicd
DOCKER_RESTART = no

# Node containers of the kind cluster in this workspace's state. Read from the
# state, not a fixed name: each workspace's tfvars name their own cluster. Prints
# nothing in external-cluster mode (vind) or without state.
KIND_NODES = name=$$(tofu output -json cluster 2>/dev/null | yq -p json '.[0].name // ""') && \
	if [ -n "$$name" ]; then docker ps -aq --filter "label=io.x-k8s.kind.cluster=$$name"; fi

# Var-file fed to every `tofu apply`. Defaults to the helm (olm-less) flavor.
# Override for the olm cluster, e.g. `make apply TFVARS=terraform-batman.tfvars`.
# Note: terraform.tfvars is auto-loaded first; TFVARS overrides on top of it.
TFVARS ?= sample-helm.tfvars

# GPG_ID := 68789365A466F3CFC4D563AF9C946BF5155242C6

.DEFAULT_GOAL := help

.PHONY: help
help:  ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nNutzung:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

# Enter docker container for local development
.PHONY: docker-run
docker_run:
#	docker run --rm -it \

# Execute prepare tests within the docker container
#		-e TF_VAR_folder_id \
#		-e TF_VAR_billing_account \

.PHONY: docker-test-prepare
docker_test_prepare:
#	docker run --rm -it \

# Clean up test environment within the docker container
.PHONY: docker-test-cleanup
docker_test_cleanup:
#	docker run --rm -it \

# Execute integration tests within the docker container
.PHONY: docker-test-integration
docker-test-integration:
#	docker run --rm -it \

.PHONY: docker-test-lint
docker-test-lint: ## Execute lint tests within the docker container
	docker run --rm -it \
		-v $(CURDIR):/workspace \
		$(REGISTRY_URL)/${DOCKER_IMAGE_DEVELOPER_TOOLS}:${DOCKER_TAG_VERSION_DEVELOPER_TOOLS} \
		/usr/local/bin/test_lint.sh

.PHONY: docker-generate-docs
docker-generate-docs: ## Generate documentation
	docker run --rm -it \
		-v $(CURDIR):/workspace \
		$(REGISTRY_URL)/${DOCKER_IMAGE_DEVELOPER_TOOLS}:${DOCKER_TAG_VERSION_DEVELOPER_TOOLS} \
		/bin/bash -c 'source /usr/local/bin/task_helper_functions.sh && generate_docs'

# Alias for backwards compatibility
.PHONY: generate-docs
generate_docs: docker-generate-docs

# The k8s/helm/kubectl providers derive their connection from the kind_cluster
# resource, and alekc/kubectl requires a usable kube config at plan time. So a
# single cold `tofu apply` fails ("KUBERNETES_MASTER") before the cluster exists.
# Create the cluster first (no-op if it already exists, or in external-cluster
# mode where kind_cluster is count=0), then reconcile everything in one command.
.PHONY: apply
apply: ## Reconcile everything (creates the kind cluster first if needed)
	@port=$$(../tools/argocd-port terraform.tfvars $(TFVARS)) && \
	tofu apply -target=kind_cluster.default -var-file=$(TFVARS) -var argocd_host_port=$$port -auto-approve && \
	tofu apply -var-file=$(TFVARS) -var argocd_host_port=$$port -auto-approve && \
	if [ "$$port" != 0 ]; then echo "Argo CD: http://localhost:$$port"; fi

.PHONY: repick-argocd-port
repick-argocd-port: ## Pick another Argo CD host port for this workspace; the next apply recreates the cluster on it
	@../tools/host-port .argocd-port-$$(tofu workspace show) --new >/dev/null && \
	echo "Argo CD port for workspace $$(tofu workspace show): $$(cat .argocd-port-$$(tofu workspace show)); make apply recreates the cluster on it"

.PHONY: apply-raw
apply-raw: ## Plain single-pass apply (assumes cluster/kubeconfig already exists)
	@port=$$(../tools/argocd-port terraform.tfvars $(TFVARS)) && \
	tofu apply -var-file=$(TFVARS) -var argocd_host_port=$$port -auto-approve

.PHONY: quick-destroy
quick-destroy: ## Quick destruction: remove this workspace's kind nodes, then forget its state
	{ $(KIND_NODES); } | xargs -r docker rm -f
	tofu state list | cut -f 1 -d '[' | sort | uniq | xargs -r tofu state rm

.PHONY: docker-update-restart
docker-update-restart: ## Update Docker Restart Policy of this workspace's kind nodes
	{ $(KIND_NODES); } | xargs -r docker update --restart=$(DOCKER_RESTART)

.PHONY: argocd-update-nodeport
argocd-update-nodeport: ## Update ArgoCD Nodeport (TODO: : ArgoCD CRD does not allow setting a known port)
	kubectl patch service argocd-server -n argocd \
		-p '{"spec": {"ports": [{"port": 80, "nodePort": 31080, "protocol": "TCP", "targetPort": 8080}], "type": "NodePort"}}'


.PHONY: run-pull-registry-proxy
run-registry-proxy: ## Run pull through registry proxy/-ies
	docker run -d --name docker-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://registry-1.docker.io registry:2
	docker run -d --name quay-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://quay.io registry:2
	docker run -d --name k8s-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://registry.k8s.io registry:2
	docker run -d --name ghcr-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://ghcr.io registry:2

.PHONY: run-push-registry
run-registry: ## Run docker registry (host port kept in tf/.registry-port; push to localhost:<it>/<image>)
	docker run -d --name registry --restart=always --net=kind \
    	-p 127.0.0.1:$$(../tools/host-port .registry-port):5000 registry:2
	@echo "registry: push to localhost:$$(cat .registry-port)/<image>; the nodes pull it as localhost:5000/<image>"

.PHONY: show-connections
show-connections: ## Show submariner/ocm connections
	KUBECONFIG="argocd-conductr-config:examples/generic/argocd-conductr-spoke-config" subctl show connections
	KUBECONFIG="argocd-conductr-config:examples/generic/argocd-conductr-spoke-config" kubectl --context kind-argocd-conductr get managedcluster

