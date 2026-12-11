.DEFAULT_GOAL 	:= start

VERSION 				?= latest

# Go variables
GO 							?= go
GO_TOOL 				?= $(GO) tool
GO_RELEASER 		?= $(GO_TOOL) github.com/goreleaser/goreleaser/v2
GO_LINT 				?= $(GO_TOOL) github.com/golangci/golangci-lint/v2/cmd/golangci-lint
GO_TEST 				?= $(GO_TOOL) gotest.tools/gotestsum --format pkgname
GO_AIR 					?= $(GO_TOOL) github.com/air-verse/air
GO_KIND 				?= $(GO_TOOL) sigs.k8s.io/kind/cmd/kind
GO_HELM 				?= helm
GO_DOCKER				?= docker

# HELM
HELM_INDEX 			?= $(GO_TOOL) github.com/zeiss/pkg/cmd/helm/index
HELM_PACKAGE 		?= $(GO_TOOL) github.com/zeiss/pkg/cmd/helm/package
HELM_RELEASE 		?= $(GO_TOOL) github.com/zeiss/pkg/cmd/helm/release
HELM_UPDATE 		?= $(GO_TOOL) github.com/zeiss/pkg/cmd/helm/update

# Variables
CLUSTER_NAME		?= kind-moonbase
CLUSTER_CONFIG	?= cluster.yaml
DOCKER_IMAGE		?= ghcr.io/zeiss/moonbase/moonbase:$(VERSION)

.PHONY: start
start: ## Start the application.
	$(GO_AIR) -c .air.toml

.PHONY: lint
lint: build-frontend fmt ## Run linter.
	$(GO_LINT) run -c ./golangci.yml ./...

.PHONY: fmt
fmt: ## Run go fmt against code.
	$(GO_TOOL) mvdan.cc/gofumpt -w .

.PHONY: release
release: ## Release the binary file.
	$(GO_RELEASER) release --clean
	@echo "✅ Release completed successfully."

.PHONY: build-frontend
build-frontend: ## Build the frontend.
	@pnpm --prefix=./ui ci
	@pnpm --prefix=./ui run build
	@echo "✅ Frontend built successfully."

.PHONY: build
build: build-frontend ## Build the application.
	$(GO_RELEASER) release --clean --snapshot
	@echo "✅ Application built successfully."

.PHONY: helm/update
helm/update: ## Update helm dependencies.
	$(GO_HELM_UPDATE) --file helm/Chart.yaml --version ${RELEASE_VERSION}
	@echo "✅ Helm dependencies updated successfully."

.PHONY: cluster-create
cluster-create: ## Create a local Kubernetes cluster using kind.
	$(GO_KIND) create cluster --config $(CLUSTER_CONFIG)
	@echo "✅ Kind cluster created successfully."

.PHONY: cluster-delete
cluster-delete: ## Destroy the local Kubernetes cluster using kind.
	$(GO_KIND) delete cluster --name $(CLUSTER_NAME)
	@echo "✅ Kind cluster destroyed successfully."

.PHONY: cluster-export
cluster-export: ## Export the kind cluster configuration.
	$(GO_KIND) export kubeconfig --name $(CLUSTER_NAME)
	@echo "✅ Kind cluster configuration exported successfully."

.PHONY: cluster-load
cluster-load: ## Load the Docker image into the local Kubernetes cluster.
	$(GO_DOCKER) tag $(DOCKER_IMAGE)-arm64 $(DOCKER_IMAGE)
	$(GO_KIND) load docker-image $(DOCKER_IMAGE) --name $(CLUSTER_NAME)
	@echo "✅ Docker image loaded into the local Kubernetes cluster."

.PHONY: cluster-postgres
cluster-postgres: ## Deploy PostgreSQL to the local Kubernetes cluster.
	$(GO_KIND) apply -f cluster.postgres.yml
	@echo "✅ PostgreSQL deployed successfully."

.PHONY: cluster-install
cluster-install: ## Install the application on the local Kubernetes cluster.
	$(GO_HELM) install my-moonbase ./helm --set global.image.tag=$(VERSION) --set config.superUser.create=true --set config.superUser.password=demo1234 --set config.postgres.url=postgresql://postgres:password@postgres-svc:5432/moonbase
	@echo "✅ Application installed successfully."

.PHONY: cluster-setup
cluster-setup: cluster-create cluster-postgres ## Set up the local Kubernetes cluster.
	@echo "✅ Cluster setup completed."

.PHONY: vet
vet: ## Run go vet against code.
	$(GO) vet ./...

.PHONY: test
test: build-frontend fmt vet ## Run tests.
	$(GO) test -cover .

.PHONY: jstypes
jstypes: ## Generate JS types.
	go run ./plugins/jsvm/internal/types/types.go

.PHONY: test-report
test-report: ## Generate test report.
	go test ./... -v --cover -coverprofile=coverage.out
	go tool cover -html=coverage.out

.PHONY: clean
clean: ## Remove previous build.
	@rm -rf .test .dist
	@rm -rf pb_data
	@rm -rf ui/dist
	@find . -type f -name '*.gen.go' -exec rm {} +
	@$(GO_LINT) cache clean
	@$(GO) clean -modcache
	@git checkout go.mod
