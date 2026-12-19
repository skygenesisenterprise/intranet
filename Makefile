# Intranet — developer & operator interface.
#
# A thin layer over the tools that already exist in the repository (pnpm,
# docker, docker compose). No build or deployment logic is duplicated here:
# every target calls the underlying tool directly.
#
# This Makefile targets the Intranet website/platform stack:
# website (client), API/control plane, PostgreSQL, Redis and Traefik.
#
#   make help

SHELL := /bin/bash
.DEFAULT_GOAL := help

# --- Configuration ----------------------------------------------------------
# INTRANET_VERSION is the image tag consumed by Compose (`latest` by default).
# INTRANET_IMAGE is the single image used by both client and api roles.
# INTRANET_PORT / INTRANET_API_PORT are intentionally not set here so
# docker-compose.yml resolves them from .env or its own defaults.
INTRANET_VERSION  ?= latest
INTRANET_REGISTRY ?= ghcr.io/skygenesisenterprise
INTRANET_IMAGE    ?= $(INTRANET_REGISTRY)/intranet

PNPM    ?= pnpm
COMPOSE ?= docker compose
DOCKER  ?= docker

# Local build version tag: v<major>.<minor>.<patch> from the website package.
APP_VERSION   := $(shell node -p "require('./apps/intranet/package.json').version" 2>/dev/null || echo 0.0.0)
IMAGE_VERSION ?= v$(APP_VERSION)
GIT_SHA       := $(shell git rev-parse --short HEAD 2>/dev/null || echo dev)

# --- Runtime environment ----------------------------------------------------
# Single product/image. These values are exported for Compose/runtime config.
override INTRANET_FLAVOR  := intranet
override INTRANET_PRODUCT := intranet
override IS_CLOUD        := false

# Exported to Compose so image tags and runtime variables stay in sync.
COMPOSE_ENV = \
	INTRANET_FLAVOR=$(INTRANET_FLAVOR) \
	INTRANET_PRODUCT=$(INTRANET_PRODUCT) \
	IS_CLOUD=$(IS_CLOUD) \
	INTRANET_IMAGE=$(INTRANET_IMAGE) \
	INTRANET_VERSION=$(INTRANET_VERSION) \
	INTRANET_MODE=production \
	NODE_ENV=production

# Development profile: same services, dev image target, hot reload.
COMPOSE_ENV_DEV = \
	INTRANET_FLAVOR=$(INTRANET_FLAVOR) \
	INTRANET_PRODUCT=$(INTRANET_PRODUCT) \
	IS_CLOUD=$(IS_CLOUD) \
	INTRANET_IMAGE=$(INTRANET_IMAGE) \
	INTRANET_VERSION=dev \
	INTRANET_BUILD_TARGET=dev \
	INTRANET_MODE=development \
	INTRANET_RUN_MIGRATIONS=1 \
	NODE_ENV=development

COMPOSE_ALL_PROFILES = --profile prod --profile dev

COMPOSE_UP      = $(COMPOSE_ENV) $(COMPOSE) --profile prod up -d --build
COMPOSE_DEV     = $(COMPOSE_ENV_DEV) $(COMPOSE) --profile dev up --build --watch
COMPOSE_BUILD   = $(COMPOSE_ENV) $(COMPOSE) --profile prod build client api
COMPOSE_DOWN    = $(COMPOSE) $(COMPOSE_ALL_PROFILES) down --remove-orphans --timeout 15
COMPOSE_PS      = $(COMPOSE) $(COMPOSE_ALL_PROFILES) ps -a
COMPOSE_LOGS    = $(COMPOSE) $(COMPOSE_ALL_PROFILES) logs -f
COMPOSE_RESTART = $(COMPOSE_ENV) $(COMPOSE) --profile prod restart
COMPOSE_CONFIG  = $(COMPOSE_ENV) $(COMPOSE) $(COMPOSE_ALL_PROFILES) config

IMAGE_TAGS         = -t $(INTRANET_IMAGE):$(IMAGE_VERSION) -t $(INTRANET_IMAGE):latest -t $(INTRANET_IMAGE):sha-$(GIT_SHA)
IMAGE_PLATFORM_FLAG = $(if $(INTRANET_PLATFORMS),--platform $(INTRANET_PLATFORMS),)

.PHONY: help deps install dev build test typecheck lint format-and-lint-fix \
        docker-env docker-build docker-up docker-down docker-restart docker-logs docker-ps docker-config docker-dev \
        image-tags image-build image-pull image-push image-inspect \
        migrate backup restore doctor update clean \
        logs restart status

# ---------------------------------------------------------------------------
# Help
# ---------------------------------------------------------------------------
help: ## Show this help
	@echo "Intranet — available commands:"
	@echo ""
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Image (dev): $(INTRANET_IMAGE):dev"
	@echo "Image:     $(INTRANET_IMAGE):$(IMAGE_VERSION) (also :latest, :sha-$(GIT_SHA))"
	@echo "Consumed:  $(INTRANET_IMAGE):$(INTRANET_VERSION)"
	@echo ""
	@echo "Examples:  make docker-env                  # create .env with generated secrets"
	@echo "           make docker-up                   # build/start prod stack (single image)"
	@echo "           make docker-dev                  # run dev stack with hot reload (single image)"
	@echo "           make docker-logs SERVICE=api     # follow API logs"
	@echo "           make migrate                     # apply database migrations once"
	@echo "           make image-build                 # build local image tags"

# ---------------------------------------------------------------------------
# Local development (host toolchain)
# ---------------------------------------------------------------------------
deps: ## Install workspace dependencies (pnpm install --frozen-lockfile)
	$(PNPM) install --frozen-lockfile

install: docker-env ## Create .env (if missing) and start the prod stack
	@$(MAKE) docker-up

dev: ## Run the website in development mode on the host (pnpm web:dev)
	$(PNPM) web:dev

build: ## Build workspace packages (pnpm build)
	$(PNPM) build

test: ## Run website tests
	$(PNPM) --filter @intranet/website test

typecheck: ## Type-check the workspace
	$(PNPM) typecheck

lint: ## Lint/format check
	$(PNPM) lint

format-and-lint-fix: ## Apply Biome lint/format fixes
	$(PNPM) format-and-lint:fix

# ---------------------------------------------------------------------------
# Docker — cloud stack (postgres, redis, traefik, client, api)
#
# prod profile: production image targets (client + api roles)
# dev profile:  development image target with hot reload/watch
#
# PostgreSQL and Redis are internal-only. The website and API are published.
# ---------------------------------------------------------------------------
docker-env: ## Create .env from .env.example with generated secrets (if missing)
	@node -e 'const fs=require("node:fs"),crypto=require("node:crypto");const keys=["POSTGRES_PASSWORD","REDIS_PASSWORD","BETTER_AUTH_SECRET"];const exists=fs.existsSync(".env");let text=exists?fs.readFileSync(".env","utf8"):fs.readFileSync(".env.example","utf8");let changed=!exists;for(const key of keys){const re=new RegExp("^"+key+"=(.*)$$","m");const m=text.match(re);const value=crypto.randomBytes(32).toString("hex");if(!m){text+=(text.endsWith("\n")?"":"\n")+key+"="+value+"\n";changed=true;}else if(!m[1].trim()){text=text.replace(re,key+"="+value);changed=true;}}if(changed){fs.writeFileSync(".env",text);console.log(exists?"==> .env updated with missing generated secrets":"==> .env created from .env.example with generated secrets");}else{console.log("==> .env already exists");}'

docker-build: ## Build the client and API images
	@echo "==> building image=$(INTRANET_IMAGE)"
	$(COMPOSE_BUILD)

docker-up: ## Build and start the prod stack
	@echo "==> starting image=$(INTRANET_IMAGE):$(INTRANET_VERSION)"
	$(COMPOSE_UP)

docker-down: ## Stop the stack (volumes are preserved)
	@echo "==> stopping stack (data volumes preserved)"
	$(COMPOSE_DOWN)

docker-restart: ## Restart the stack without rebuilding
	$(COMPOSE_RESTART)

docker-logs: ## Follow logs (optionally: make docker-logs SERVICE=api)
	@if [ -n "$(SERVICE)" ]; then \
		$(COMPOSE_LOGS) $(SERVICE); \
	else \
		$(COMPOSE_LOGS); \
	fi

docker-ps: ## Show stack status
	$(COMPOSE_PS)

docker-config: docker-env ## Validate and print the resolved Compose configuration
	$(COMPOSE_CONFIG)

docker-dev: docker-env ## Run the dev stack with hot reload
	@echo "==> starting dev image=$(INTRANET_IMAGE):dev"
	$(COMPOSE_DEV)

migrate: ## Apply database migrations once (one-off API run)
	$(COMPOSE_ENV) $(COMPOSE) --profile prod run --rm api migrate

# ---------------------------------------------------------------------------
# Images
# ---------------------------------------------------------------------------
image-tags: ## Print local image tags
	@echo $(INTRANET_IMAGE):$(IMAGE_VERSION)
	@echo $(INTRANET_IMAGE):latest
	@echo $(INTRANET_IMAGE):sha-$(GIT_SHA)

image-build: ## Build the local image (tags: v<version>, latest, sha-<sha>)
	@echo "==> building $(INTRANET_IMAGE) version=$(IMAGE_VERSION) sha=$(GIT_SHA)"
	$(DOCKER) buildx build \
		--file Dockerfile \
		--target platform \
		--build-arg INTRANET_VERSION=$(IMAGE_VERSION) \
		--build-arg INTRANET_FLAVOR=$(INTRANET_FLAVOR) \
		--build-arg INTRANET_PRODUCT=$(INTRANET_PRODUCT) \
		$(IMAGE_PLATFORM_FLAG) $(IMAGE_TAGS) --load .

image-pull: ## Pull the published image
	$(DOCKER) pull $(INTRANET_IMAGE):$(INTRANET_VERSION)

image-push: ## Push local image tags (docker login first)
	@for tag in $(INTRANET_IMAGE):$(IMAGE_VERSION) $(INTRANET_IMAGE):latest $(INTRANET_IMAGE):sha-$(GIT_SHA); do \
		echo "==> pushing $$tag"; \
		$(DOCKER) push "$$tag" || exit 1; \
	done

image-inspect: ## Show local image details and labels
	$(DOCKER) image inspect \
		--format 'id={{.Id}}{{"\n"}}tags={{.RepoTags}}{{"\n"}}labels={{json .Config.Labels}}' \
		$(INTRANET_IMAGE):$(IMAGE_VERSION)

# ---------------------------------------------------------------------------
# Operations
# ---------------------------------------------------------------------------
backup: ## Dump PostgreSQL into ./backups/<timestamp>.sql
	@mkdir -p backups
	@$(COMPOSE) --profile prod exec -T postgres sh -c 'pg_dump -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"' \
		> backups/intranet-$(shell date +%Y%m%d_%H%M%S).sql
	@echo "==> backup written to backups/"

restore: ## Restore a SQL dump: make restore FILE=backups/intranet-<date>.sql
	@test -n "$(FILE)" || { echo "usage: make restore FILE=backups/intranet-<date>.sql"; exit 1; }
	@test -f "$(FILE)" || { echo "==> $(FILE) not found"; exit 1; }
	@$(COMPOSE) --profile prod exec -T postgres sh -c 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"' < $(FILE)
	@echo "==> restored $(FILE)"

doctor: ## Check local Docker/config health
	@echo "Intranet Doctor"
	@echo "===================="
	@echo ""
	@echo "System:"
	@command -v docker >/dev/null 2>&1 && echo "✓ Docker" || echo "✗ Docker missing"
	@docker compose version >/dev/null 2>&1 && echo "✓ Docker Compose" || echo "✗ Docker Compose missing"
	@docker buildx version >/dev/null 2>&1 && echo "✓ Docker Buildx" || echo "✗ Docker Buildx missing"
	@echo ""
	@echo "Configuration:"
	@test -f .env && echo "✓ .env exists" || echo "✗ .env missing (run: make docker-env)"
	@grep -qE '^POSTGRES_PASSWORD=.+' .env 2>/dev/null && echo "✓ POSTGRES_PASSWORD set" || echo "✗ POSTGRES_PASSWORD missing"
	@grep -qE '^REDIS_PASSWORD=.+' .env 2>/dev/null && echo "✓ REDIS_PASSWORD set" || echo "✗ REDIS_PASSWORD missing"
	@grep -qE '^BETTER_AUTH_SECRET=.{32,}' .env 2>/dev/null && echo "✓ BETTER_AUTH_SECRET looks strong" || echo "✗ BETTER_AUTH_SECRET missing or too short"
	@echo ""
	@echo "Product:"
	@echo "  image — $(INTRANET_IMAGE):$(INTRANET_VERSION)"
	@echo ""
	@echo "Runtime:"
	@$(COMPOSE_PS) 2>&1 | tail -10
	@echo ""
	@echo "Storage:"
	@docker volume ls | grep intranet && echo "✓ Intranet volumes present" || echo "✗ No intranet volumes found"

update: ## Pull latest revision and restart the stack
	@git pull
	@$(MAKE) docker-up

clean: ## Remove local build artifacts
	rm -rf apps/*/.next apps/*/dist packages/*/dist
	find . -name '*.tsbuildinfo' -not -path './node_modules/*' -delete
	rm -f .make-product
