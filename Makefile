# ============================================================================
# Fiber Boilerplate - Makefile
# Supports both Docker and Podman automatically
# ============================================================================

# --- Container Runtime Detection ---
# Auto-detect: prefer podman, fallback to docker
ifeq ($(shell command -v podman 2>/dev/null),)
    CONTAINER_ENGINE := docker
    COMPOSE_CMD := docker compose
else
    CONTAINER_ENGINE := podman
    COMPOSE_CMD := podman-compose
endif

# Allow manual override: make CONTAINER_ENGINE=docker ...
ifeq ($(CONTAINER_ENGINE),docker)
    COMPOSE_CMD := docker compose
endif
ifeq ($(CONTAINER_ENGINE),podman)
    COMPOSE_CMD := podman-compose
endif

# --- Project Config ---
APP_NAME    := fiber-boilerplate
MAIN_PATH   := ./cmd/server/main.go
BINARY      := ./bin/$(APP_NAME)
COMPOSE_FILE := docker-compose.yml

# --- Go Config ---
GOFLAGS ?=

# ============================================================================
# Help
# ============================================================================
.PHONY: help
help: ## Show this help
	@echo ""
	@echo "  $(APP_NAME) — Makefile"
	@echo "  Container engine: $(CONTAINER_ENGINE)"
	@echo "  Compose command:  $(COMPOSE_CMD)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""

.DEFAULT_GOAL := help

# ============================================================================
# Development
# ============================================================================
.PHONY: run dev build clean tidy fmt lint test

run: ## Run the app directly (go run)
	go run $(MAIN_PATH)

dev: db-up run ## Start DB + run the app

build: ## Build the binary
	@mkdir -p ./bin
	go build $(GOFLAGS) -o $(BINARY) $(MAIN_PATH)

clean: ## Remove built binary
	rm -rf ./bin

tidy: ## Run go mod tidy
	go mod tidy

fmt: ## Format Go code
	go fmt ./...

lint: ## Run go vet
	go vet ./...

test: ## Run all tests
	go test -v ./...

# ============================================================================
# Database / Compose
# ============================================================================
.PHONY: db-up db-down db-restart db-logs db-ps

db-up: ## Start database container
	$(COMPOSE_CMD) -f $(COMPOSE_FILE) up -d

db-down: ## Stop database container
	$(COMPOSE_CMD) -f $(COMPOSE_FILE) down

db-restart: db-down db-up ## Restart database container

db-logs: ## Tail database container logs
	$(COMPOSE_CMD) -f $(COMPOSE_FILE) logs -f

db-ps: ## Show running containers
	$(COMPOSE_CMD) -f $(COMPOSE_FILE) ps

# ============================================================================
# Full Compose Lifecycle
# ============================================================================
.PHONY: up down restart logs ps

up: db-up ## Alias for db-up

down: db-down ## Alias for db-down

restart: db-restart ## Alias for db-restart

logs: db-logs ## Alias for db-logs

ps: db-ps ## Alias for db-ps

# ============================================================================
# Docker/Podman Info
# ============================================================================
.PHONY: info

info: ## Show detected container engine info
	@echo "Container Engine : $(CONTAINER_ENGINE)"
	@echo "Compose Command  : $(COMPOSE_CMD)"
	@$(CONTAINER_ENGINE) --version
	@$(COMPOSE_CMD) version 2>/dev/null || echo "  (compose not available)"
