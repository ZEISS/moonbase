.DEFAULT_GOAL := start

# Go variables
GO 					?= go
GO_TOOL 			?= $(GO) tool
GO_RELEASER 		?= $(GO_TOOL) github.com/goreleaser/goreleaser/v2
GO_LINT 			?= $(GO_TOOL) github.com/golangci/golangci-lint/v2/cmd/golangci-lint
GO_TEST 			?= $(GO_TOOL) gotest.tools/gotestsum --format pkgname
GO_AIR 				?= $(GO_TOOL) github.com/air-verse/air

.PHONY: start
start: ## Start the application.
	$(GO_AIR) -c .air.toml

.PHONY: lint
lint: fmt ## Run linter.
	$(GO_LINT) run -c ./golangci.yml ./...

.PHONY: fmt
fmt: ## Run go fmt against code.
	$(GO_TOOL) mvdan.cc/gofumpt -w .

.PHONY: build-frontend
build-frontend: ## Build the frontend.
	npm --prefix=./ui ci && npm --prefix=./ui run build

.PHONY: vet
vet: ## Run go vet against code.
	$(GO) vet ./...

.PHONY: test
test: fmt vet ## Run tests.
	mkdir -p .test/reports
	$(GO_TEST) --junitfile .test/reports/unit-test.xml -- -count=1 -short -cover -coverprofile .test/reports/unit-test-coverage.out ./...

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
	@find . -type f -name '*.gen.go' -exec rm {} +
	@$(GO_LINT) cache clean
	@$(GO) clean -modcache
	@git checkout go.mod
