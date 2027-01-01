KUBECTL=kubectl
# CA_CERTS_FILE=/etc/ssl/certs/ca-certificates.crt
CA_FILES_ROOT=apps/infra/openshift-config
CA_KEY=$(CA_FILES_ROOT)/ca-tls.key
CA_CERT=$(CA_FILES_ROOT)/ca-tls.crt
CA_SUBJ=/C=DE/ST=Hamburg/L=Hamburg/O=My Company/CN=My Root CA
CA_CNF=$(CA_FILES_ROOT)/ca-tls.cnf

SSH_PUB_KEY=keys/id_rsa-argocd-conductr.pub
ARGOCD_NS=argocd
MONITORING_NS=openshift-user-workload-monitoring
# Shared per-component class overlay (envs/kind)
ARGO_CLASS=kind
# The helm flavor's (the Hub's) argo-cd values
ARGO_HELM_ENV=kind-helm
AMTOOL_OUTPUT=simple
# The git server the hub reads its config from, chosen at `make cluster-up`:
# gitea (default: the hub's in-cluster Gitea, the Change loop in seconds), github or a repo URL
GIT_SERVER ?= gitea
# The kind cluster the Gitea and gitops-switch targets act on: the Hub
# (kind-helm), or kind-olm's argocd-conductr. Read by tools/gitea.
export HUB_CLUSTER ?= argocd-conductr-helm
# The kube context the Hub-side targets (kargo-*, argocd-*, test) act on,
# whatever the current context is. Set it for a Hub kind did not create.
export HUB_CONTEXT ?= kind-$(HUB_CLUSTER)
# The Env HUB_CLUSTER runs: kind-olm on argocd-conductr, else the helm flavor
HUB_ENV = $(if $(filter argocd-conductr,$(HUB_CLUSTER)),kind-olm,$(ARGO_HELM_ENV))
# Kubectl on the Hub
HUB_KUBECTL = $(KUBECTL) --context $(HUB_CONTEXT)

.DEFAULT_GOAL := help

##@ General

.PHONY: help
help:  ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-33s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)
	@printf "\nKey variables (override like \033[36mmake gator-verify ARGO_CLASS=kind\033[0m):\n"
	@printf "  ARGO_HELM_ENV=%s (helm flavor values)  ARGO_CLASS=%s (shared class overlay)\n" "$(ARGO_HELM_ENV)" "$(ARGO_CLASS)"

.PHONY: install-tools
install-tools: ## Install all the tools
	mise install

target:
	mkdir target

##@ Clusters (kind + Argo CD, provisioned by OpenTofu in tf/)

# These are the entrypoints for humans: they wrap the OpenTofu module in tf/
# (which does the actual kind + cilium + Argo CD bring-up) and pick the right
# tofu workspace + tfvars per cluster, selecting it only while they run
# (tools/in-tofu-workspace), so you never touch `tofu workspace` directly.
# See tf/Makefile for the underlying `apply`/`quick-destroy` engine.

.PHONY: cloud-provider-kind
cloud-provider-kind: ## Ensure the host-side LoadBalancer helper runs (shared by all kind clusters here); CLUSTER=<name> restarts one older than that cluster
	./tools/cloud-provider-kind $(CLUSTER)

.PHONY: cluster-up
cluster-up: ## Bring up the default hub cluster (helm flavor), reading GIT_SERVER (gitea by default, github or a repo URL)
	case "$(GIT_SERVER)" in github|gitea) url="" ;; *) url="$(GIT_SERVER)" ;; esac ; \
	tools/in-tofu-workspace default $${url:+env TF_VAR_gitops_repo_url="$$url"} $(MAKE) -C tf apply
	$(MAKE) cloud-provider-kind CLUSTER=argocd-conductr-helm
	if [ "$(GIT_SERVER)" = gitea ] ; then $(MAKE) gitea-hub ; fi

.PHONY: cluster-olm-up
cluster-olm-up: ## Bring up the kind-olm flavor (cluster argocd-conductr), reading GIT_SERVER like the hub: gitea is its own
	case "$(GIT_SERVER)" in github|gitea) url="" ;; *) url="$(GIT_SERVER)" ;; esac ; \
	tools/in-tofu-workspace olm $${url:+env TF_VAR_gitops_repo_url="$$url"} $(MAKE) -C tf apply TFVARS=terraform-batman.tfvars
	$(MAKE) cloud-provider-kind CLUSTER=argocd-conductr
	if [ "$(GIT_SERVER)" = gitea ] ; then $(MAKE) gitea-hub HUB_CLUSTER=argocd-conductr ; fi

.PHONY: cluster-workload-up
cluster-workload-up: ## Bring up the second "workload" cluster (pull-model peer), reading its Gate on GIT_SERVER like the hub
	case "$(GIT_SERVER)" in github) url="" ;; gitea) url=$$(tools/gitea url) ;; *) url="$(GIT_SERVER)" ;; esac ; \
	if [ "$(GIT_SERVER)" = github ] ; then tools/require-gate "$$(yq '.spec.source.repoURL' envs/kind-helm/app-root.yaml)" ; fi ; \
	tools/in-tofu-workspace workload $${url:+env TF_VAR_gitops_repo_url="$$url"} $(MAKE) -C tf apply TFVARS=workload.tfvars
	$(MAKE) cloud-provider-kind CLUSTER=argocd-conductr-workload

# The tofu workspace of each CLUSTER cluster-down takes
tofu_workspace_hub = default
tofu_workspace_olm = olm
tofu_workspace_workload = workload
kind_cluster_hub = argocd-conductr-helm
kind_cluster_olm = argocd-conductr
kind_cluster_workload = argocd-conductr-workload

.PHONY: cluster-down
cluster-down: ## Tear down CLUSTER: hub (default), olm or workload (kind node + tofu state)
	@workspace="$(tofu_workspace_$(or $(CLUSTER),hub))" ; \
	if [ -z "$$workspace" ]; then echo "CLUSTER must be hub, olm or workload, not '$(CLUSTER)'"; exit 1; fi ; \
	tools/in-tofu-workspace "$$workspace" $(MAKE) -C tf quick-destroy
	@tools/forget-kube-context "kind-$(kind_cluster_$(or $(CLUSTER),hub))"

.PHONY: vind-up
vind-up: ## Bring up the helm-flavor default cluster on vind (vCluster in Docker) instead of kind (see docs/vind.md)
	./tools/vind.sh up

.PHONY: vind-down
vind-down: ## Tear down the vind cluster (tofu state + vcluster + exported kubeconfig)
	./tools/vind.sh down

.PHONY: kargo-connect
kargo-connect: ## Wire the workload cluster's Kargo shard to the hub control plane (see docs/kargo-promotion.md)
	./tools/kargo-shard-kubeconfig.sh

##@ Argo CD operations

.PHONY: argocd-initial-admin-password
argocd-initial-admin-password: ## Show initial ArgoCD admin password
	@./tools/argocd.sh show-pass

argocd-admin-login:  ## ArgoCD admin login
	./tools/argocd.sh login

argocd-ensure-cluster-admin: ## Ensure ArgoCD sa can do anything
	$(HUB_KUBECTL) auth can-i create pod --as=system:serviceaccount:argocd:argocd-application-controller -n kube-system

argocd-deploy: ## ArgoCD deploy guestbook
	argocd app create guestbook --repo https://github.com/argoproj/argocd-example-apps.git --path guestbook --dest-server https://kubernetes.default.svc --dest-namespace default

.PHONY: argocd-disable-sync
argocd-disable-sync: ## Disable sync for all argo cd apps
	for app in argo-cd root; do \
		argocd app set $$app --sync-policy none; \
	done
	for appset in $$($(HUB_KUBECTL) get applicationsets -n argocd -o name); do \
		$(HUB_KUBECTL) patch $$appset -n argocd --type merge -p '{"spec":{"template":{"spec":{"syncPolicy":{"automated": null}}}}}'; \
	done

.PHONY: argocd-enable-sync
argocd-enable-sync: ## Enable sync for all argo cd apps
	for app in argo-cd root; do \
		argocd app set $$app --sync-policy auto ; \
		argocd app sync $$app; \
	done

.PHONY: argocd-remove-appsets-only
argocd-remove-appsets-only: ## Remove appsets only (kind-olm: patches the Argo CD operator's ArgoCD CR; HUB_CLUSTER=argocd-conductr)
	$(HUB_KUBECTL) -n $(ARGOCD_NS) patch argocd argocd --type=merge -p='{"spec":{"applicationSet":{"enabled":false}}}'
	$(HUB_KUBECTL) -n $(ARGOCD_NS) wait --for=jsonpath='{.status.applicationSetController}'=Unknown argocd/argocd
	$(HUB_KUBECTL) -n $(ARGOCD_NS) get applicationset -o name | xargs -r -I {} $(HUB_KUBECTL) -n $(ARGOCD_NS) patch {} --type=json -p='{"metadata":{"ownerReferences":null}}' --type merge
	$(HUB_KUBECTL) -n $(ARGOCD_NS) get applicationset -o name | xargs -r $(HUB_KUBECTL) -n $(ARGOCD_NS) delete

.PHONY: argocd-generate-monitor-manifests
argocd-generate-monitor-manifests: ## Generate ArgoCD monitor manifests
	helm template --release-name argo-cd argo/argo-cd -n argocd --api-versions monitoring.coreos.com/v1 \
		-f apps/infra/argo-cd/values.yaml -f apps/infra/argo-cd/envs/$(ARGO_HELM_ENV)/values.yaml \
	| yq 'select(.kind == "ServiceMonitor")'

.PHONY: image-summary
image-summary: ## Show the images running on the Hub, by count
	$(HUB_KUBECTL) get pods --all-namespaces -o jsonpath="{.items[*].spec.containers[*].image}" | tr -s '[[:space:]]' '\n' | sort | uniq -c | sort -n | tac

##@ Kargo promotion (see docs/kargo-promotion.md)

.PHONY: kargo-setup
kargo-setup: ## Apply the Kargo project + git credentials for the repo the hub reads (Gitea, or GitHub with GITHUB_USERNAME/GITHUB_PAT)
	tools/kargo-setup

.PHONY: kargo-cluster-demo
kargo-cluster-demo: ## Run the end-to-end cluster promotion demo, hub -> workload cluster (see docs/kargo-promotion.md)
	./tools/kargo-cluster-demo.sh

##@ Test & lint (CI entrypoints)

.PHONY: test
test: ## The Hub's Baseline check against the live cluster (BASELINE_SETTLE_TIMEOUT, default 20m), plus the unit tests
	go test ./... -count=1 -timeout 1h -coverprofile cover.out -ginkgo.label-filter='!rehearsal && !pins'

.PHONY: rehearsal
rehearsal: ## Sync Rehearsal of one Env on a throwaway API server (REHEARSAL_ENV, default ARGO_HELM_ENV)
	REHEARSAL_ENV=$(or $(REHEARSAL_ENV),$(ARGO_HELM_ENV)) go test ./test -v -count=1 -timeout 20m -ginkgo.label-filter=rehearsal

.PHONY: shared-pins
shared-pins: ## Check the Shared Components' pins match flux-conductr's on GitHub (its branch: siblingRef in test/shared-components.yaml)
	go test ./test -count=1 -ginkgo.label-filter=pins

.PHONY: test-watch
test-watch: ## Watch tests (needs the ginkgo CLI, which .tool-versions does not pin)
	ginkgo watch ./...

.PHONY: test-prom-rules
test-prom-rules: target ## Unit test prometheus rules
	helm template --release-name monitoring apps/infra/openshift-user-workload-monitoring -n $(MONITORING_NS)  \
		-f apps/infra/openshift-user-workload-monitoring/values.yaml -f apps/infra/openshift-user-workload-monitoring/envs/$(ARGO_CLASS)/values.yaml \
	| yq 'select(.kind == "PrometheusRule")' \
	| yq eval-all '.spec.groups[] as $$item ireduce ({"groups": []}; .groups += [$$item])' - > apps/infra/openshift-user-workload-monitoring/prom-test-rules.yaml
	cd apps/infra/openshift-user-workload-monitoring && promtool test rules test.yaml
	yq '.spec' apps/infra/tetragon-policies/envs/kind/monitoring/prometheusrule.yaml > target/tetragon-rules.yaml
	cp apps/infra/tetragon-policies/envs/kind/monitoring/prom-test.yaml target/tetragon-prom-test.yaml
	cd target && promtool test rules tetragon-prom-test.yaml

.PHONY: fmt
fmt: ## Format
	tofu fmt --check --recursive

.PHONY: lint
lint: ## Lint go/opentofu
	go vet ./...
	tflint --recursive

.PHONY: check-tickets
check-tickets: ## Refuse a Ticket that could run a shell command, or one in the old place
	tools/check-tickets

.PHONY: policy-check
policy-check: ## Kyverno Deny policies against everything the helm flavor's apps render (Kyverno CLI)
	tools/policy-check $(ARGO_HELM_ENV)

.PHONY: gator-verify
gator-verify: target ## Gator verify kind-olm's Gatekeeper templates and constraints
	kustomize build apps/infra/gatekeeper-library/envs/$(ARGO_CLASS) | yq 'select(.kind == "ConstraintTemplate")' > target/template.yaml
	gator verify apps/infra/gatekeeper-library/...

##@ Recordings (assets/*.cast, the README's GIFs)

.PHONY: record-bring-up
record-bring-up: ## Record a cold Hub bring-up into assets/bring-up.cast; refuses while the Hub exists, even stopped
	@nodes=$$(docker ps -aq --filter "label=io.x-k8s.kind.cluster=$(kind_cluster_hub)") || exit 1 ; \
	if [ -n "$$nodes" ] ; then \
		echo "The Hub $(kind_cluster_hub) exists; recording needs a cold start. Run 'make cluster-down' first (it discards the Hub's Gitea and promotion state)."; exit 1; fi
	tools/record-session bring-up

.PHONY: record-change-loop
record-change-loop: ## Record the Change loop on the running Hub into assets/change-loop.cast; pushes a demo commit to its Gitea, then HEAD again
	tools/record-from-clone change-loop

.PHONY: record-refused-push
record-refused-push: ## Record a push the Sync Rehearsal refuses into assets/refused-push.cast (needs a running Hub, pushes HEAD to its Gitea)
	tools/record-from-clone refused-push

.PHONY: record-promotion
record-promotion: ## Record kargo-cluster-demo into assets/promotion.cast from a clone; needs the Workload Cluster connected and a first Freight on cluster-prod
	tools/record-from-clone promotion

.PHONY: render-recordings
render-recordings: ## Render every assets/*.cast to its GIF and print the speed for its caption (needs no cluster, but render-recordings from the maintainer's dotfiles)
	@command -v render-recordings >/dev/null || { echo "render-recordings is not installed; it comes from https://github.com/deas/dotfiles"; exit 1; }
	render-recordings

##@ GitOps repo settings

.PHONY: set-gitops-repo
set-gitops-repo: ## Set gitops repo to NEW_URL
	if [ -z "$(NEW_URL)" ] ; then echo "NEW_URL must not be empty"; exit 1; fi
	old_url=$$(grep repoURL: envs/kind-helm/app-root.yaml | sed -e s,'.*repoURL: ',,g); find envs -iname "*.yaml" | while read f ; do sed -i "s,$${old_url},$(NEW_URL),g" "$${f}"; done

.PHONY: gitea-hub
gitea-hub: ## Move a running hub (HUB_CLUSTER) onto its in-cluster Gitea: wait for it, push the current branch, switch
	tools/gitea wait
	$(MAKE) gitea-push
	$(MAKE) gitops-switch TO=gitea

.PHONY: gitea-push
gitea-push: ## Push the current branch to HUB_CLUSTER's in-cluster Gitea, envs rewritten to read it, once its Env's Sync Rehearsal passes (REHEARSAL=skip overrides)
	tools/rehearse-commit $(HUB_ENV)
	tools/gitea push

.PHONY: gitops-push
gitops-push: ## Push the current branch to PUSH_URL, envs rewritten to read REPO_URL (another git server)
	tools/gitops-push "$(PUSH_URL)" "$(REPO_URL)"

.PHONY: gitops-switch
gitops-switch: ## Point HUB_CLUSTER's root app at TO: github (the checkout's URL), gitea, or a repo URL
	case "$(TO)" in \
	  github) url=$$(yq '.spec.source.repoURL' envs/kind-helm/app-root.yaml) ;; \
	  gitea) url=$$(tools/gitea url) ;; \
	  "") echo "TO must be github, gitea or a repo URL"; exit 1 ;; \
	  *) url="$(TO)" ;; \
	esac ; \
	$(KUBECTL) --context kind-$(HUB_CLUSTER) -n argocd patch application root --type merge -p "{\"spec\":{\"source\":{\"repoURL\":\"$${url}\"}}}" ; \
	$(KUBECTL) --context kind-$(HUB_CLUSTER) -n argocd annotate application root argocd.argoproj.io/refresh=hard --overwrite

##@ Keys & secrets

.PHONY: gen-keys
gen-keys: ## Generate ssh keys
	./tools/gen-keys.sh

.PHONY: gh-add-deploy-key
gh-add-deploy-key: ## Add Deployment key to github
	gh repo deploy-key add keys $(SSH_PUB_KEY)

.PHONY: argocd-sealed-secret-create
argocd-sealed-secret-create: ## Create sealed secret for argo cd repo
	kubeseal -n $(ARGOCD_NS) --cert assets/kubeseal.pem --format yaml < keys/secret-argocd-repo.yaml > apps/infra/private/base/sealedsecret-argocd-repo.yaml

age-create-key: ## Generate age key (./key.txt)
	age-keygen -o ./key.txt

create-age-secret: ## Create sops-age secret from ./key.txt
	cat ./key.txt | $(KUBECTL) create secret generic sops-age --namespace=argocd \
		--from-file=key.txt=/dev/stdin

##@ CA & OpenShift

.PHONY: gen-ca-key
gen-ca-key: ## Generate CA key
	openssl genpkey -algorithm RSA -out "$(CA_KEY)"

.PHONY: gen-ca-cert
gen-ca-cert: ## Generate CA cert
	openssl req -new -x509 -days 3650 -key "$(CA_KEY)" -out "$(CA_CERT)" -config "$(CA_CNF)" -subj "$(CA_SUBJ)"

.PHONY: gen-ca-sealedsecret
gen-ca-sealedsecret: ## Generate CA sealed secret
	$(KUBECTL) create secret generic custom-ca --namespace=openshift-operators --from-file=tls.crt=$(CA_CERT) --from-file=tls.key=$(CA_KEY) --dry-run=client -o yaml \
		| kubeseal -n openshift-operators --cert assets/kubeseal.pem --format yaml \
		> apps/infra/private/base/sealedsecret-custom-ca.yaml

# /usr/local/share/ca-certificates/extra/mitmproxy-ca-cert.crt
.PHONY: create-ca-res
create-ca-res: $(CA_FILES_ROOT)/base/configmap-user-ca-bundle.yaml

.PHONY: create-user-ca-certs-res
create-user-ca-certs-res: $(CA_FILES_ROOT)/base/configmap-user-ca-bundle.yaml ## Create User CA bundle

target/manifest-ca-certs.yaml: target ## Recreate ca certs manifests
	cat $(CA_FILES_ROOT)/*.crt | $(KUBECTL) create configmap ca-certs --from-file=ca-certificates.crt=/dev/stdin --dry-run=client -o yaml > target/manifest-ca-certs.yaml

$(CA_FILES_ROOT)/base/configmap-user-ca-bundle.yaml: target ## Create openshift user ca cert manifests bundle
	cat $(CA_FILES_ROOT)/*.crt | $(KUBECTL) -n openshift-config create configmap user-ca-bundle --dry-run=client -o yaml --from-file=ca-bundle.crt=/dev/stdin \
		| yq eval '.metadata.annotations += {"reflector.v1.k8s.emberstack.com/reflection-allowed": "true","reflector.v1.k8s.emberstack.com/reflection-auto-enabled": "true", "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces": ".*"}' \
	  > $@

.PHONY: argocd-recreate-ca-res
argocd-recreate-ca-res: target/manifest-ca-certs.yaml ## Re-create ArgoCD ca certs
	$(HUB_KUBECTL) -n $(ARGOCD_NS) delete configmap ca-certs || true
	$(HUB_KUBECTL) -n $(ARGOCD_NS) create -f target/manifest-ca-certs.yaml

.PHONY: argocd-patch-openshift-auth
argocd-patch-openshift-auth: ## Patch ArgoCD to use OpenShift auth
#  Deprecated since openshift 4.11: oc -n serviceaccounts get-token argocd-dex-server
#  Needs secret in secrets property of serviceaccount
	export argocd_host=$$($(KUBECTL) -n $(ARGOCD_NS) get ing argo-cd-argocd-server -o=jsonpath='{ .spec.rules[0].host }') \
	ns=$(ARGOCD_NS) \
	sa=argocd-dex-server \
	issuer=$$(oc whoami --show-server) && \
	./assets/create-argocd-openshift-auth-patch.sh && \
	$(KUBECTL) -n $(ARGOCD_NS) patch serviceaccount argocd-dex-server --type='json' -p='[{"op": "add", "path": "/metadata/annotations/serviceaccounts.openshift.io~1oauth-redirecturi.dex", "value":"'https://$${argocd_host}/api/dex/callback'"}]'
	$(KUBECTL) -n $(ARGOCD_NS) delete pod -l app.kubernetes.io/component=dex-server
	$(KUBECTL) -n $(ARGOCD_NS) delete pod -l app.kubernetes.io/component=server

.PHONY: patch-openshift-htpass
patch-openshift-htpass: ## Patch OpenShift OAuth (Beware: Nukes default auth on CRC)
	htpasswd -bBn admin admin | $(KUBECTL) create secret generic htpass --from-file=htpasswd=/dev/stdin -n openshift-config
	$(KUBECTL) apply -f assets/oauth-cluster.yaml

##@ Monitoring

.PHONY: show-alerts
show-alerts: ## Show the alerts firing on the Hub
	@$(HUB_KUBECTL) -n $(MONITORING_NS) exec alertmanager-kube-prometheus-stack-alertmanager-0 -- amtool alert -o $(AMTOOL_OUTPUT) --alertmanager.url=http://alertmanager-operated:9093
