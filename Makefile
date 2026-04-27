include .env
export

export ROOT=$(shell pwd)

# --- TG Generator ---
TG_VER ?= 2.3.95
TG_IMAGE := tg:$(TG_VER)
TG_DOCKERFILE := ./local/tg/Dockerfile
TG_INPUT ?= ./internal/api/interfaces
TG_OUTPUT ?= ./internal/api/transport

# Универсальная команда: переменная безвредна на *nix, обязательна на Windows
DOCKER := MSYS_NO_PATHCONV=1 docker

.PHONY: tg-build
tg-build:
	@$(DOCKER) build -q -t $(TG_IMAGE) --build-arg TG_VER=$(TG_VER) -f $(TG_DOCKERFILE) .

.PHONY: tg-generate
tg-generate: tg-build
	@mkdir -p $(TG_OUTPUT) $(TG_INPUT)
	@$(DOCKER) run --rm -v "$(ROOT):/app" -w /app $(TG_IMAGE) \
		transport --services $(TG_INPUT) --out $(TG_OUTPUT) --outSwagger $(TG_INPUT)/swagger.yaml
	@echo "Successfully generated. Check $(TG_INPUT)/swagger.yaml"

.PHONY: db-up
db-up:
	@$(DOCKER) compose up -d db

.PHONY: db-down
db-down:
	@$(DOCKER) compose down db

.PHONY: migrate-up
migrate-up:
	@$(DOCKER) compose up --build migrator

.PHONY: migrate-down
migrate-down:
	@$(DOCKER) compose run --rm migrator ./migrator-app down

.PHONY: run-petstore
run-petstore: 
	@go run ./cmd/main.go

.PHONY: lint
lint: 
	@golangci-lint run

.PHONY: lint-fix
lint-fix: 
	@golangci-lint run --fix