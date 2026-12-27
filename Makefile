SHELL := /bin/bash

COMPOSE ?= docker compose

.PHONY: help up-airflow down-airflow logs-airflow up-nifi down-nifi logs-nifi down-all lint

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*##"; printf "Targets:\n"} /^[a-zA-Z0-9_-]+:.*##/ {printf "  %-16s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

up-airflow: ## Start Airflow stack (dev)
	cd services/airflow && $(COMPOSE) up -d

# down-nifi uses -v because NiFi's flow/state data sits in image-declared anonymous
# volumes (no named volumes), which plain `down` orphans but never reclaims.
# Do NOT add -v to down-airflow: postgres-db-volume holds the metadata DB.
down-airflow: ## Stop Airflow stack
	cd services/airflow && $(COMPOSE) down

logs-airflow: ## Tail Airflow logs
	cd services/airflow && $(COMPOSE) logs -f --tail=200

up-nifi: ## Start NiFi stack (dev; extracts conf.tar.gz if conf/ is missing)
	cd services/nifi && { test -f conf/nifi.properties || tar xzf conf.tar.gz; } && $(COMPOSE) up -d

down-nifi: ## Stop NiFi stack (with -v: reclaims anonymous volumes; NiFi has no named volumes)
	cd services/nifi && $(COMPOSE) down -v

logs-nifi: ## Tail NiFi logs
	cd services/nifi && $(COMPOSE) logs -f --tail=200

down-all: ## Stop all service stacks
	-$(MAKE) down-airflow
	-$(MAKE) down-nifi

lint: ## Run basic local lint checks (requires yamllint/shellcheck/npx docker)
	@command -v yamllint >/dev/null && yamllint -c .yamllint.yml . || echo "yamllint not installed, skipping"
	@command -v shellcheck >/dev/null && shellcheck services/airflow/install.sh services/airflow/airflow.sh || echo "shellcheck not installed, skipping"
	@command -v docker >/dev/null && $(COMPOSE) -f services/airflow/docker-compose.yaml config >/dev/null && $(COMPOSE) -f services/nifi/compose.yml config >/dev/null && echo "compose config ok" || echo "docker compose not available, skipping compose validation"
