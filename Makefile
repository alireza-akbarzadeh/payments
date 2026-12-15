.DEFAULT_GOAL := help

GO ?= go
COMPOSE ?= docker compose
AIR = $(GO) run github.com/air-verse/air@v1.67.6
WALLET = ./cmd/wallet

ifeq ($(OS),Windows_NT)
WALLET_BIN = bin/wallet.exe
else
WALLET_BIN = bin/wallet
endif

.PHONY: help dev watch run build test vet check up down ps logs

help:
	@echo make dev    Start Docker services and run the wallet with live reload
	@echo make watch  Run the wallet with live reload
	@echo make run    Run the wallet once
	@echo make build  Build the wallet into bin/
	@echo make test   Run Go tests
	@echo make vet    Run Go vet
	@echo make check  Run tests and vet
	@echo make up     Start PostgreSQL, Redis, and NATS
	@echo make down   Remove containers while keeping named volumes
	@echo make ps     Show Docker service status
	@echo make logs   Follow Docker service logs

dev: up

dev watch:
	$(AIR) -c .air.toml

run: build
	./$(WALLET_BIN)

build:
	$(GO) build -o $(WALLET_BIN) $(WALLET)

test:
	$(GO) test ./...

vet:
	$(GO) vet ./...

check: test vet

up:
	$(COMPOSE) up --wait --wait-timeout 120

down:
	$(COMPOSE) down

ps:
	$(COMPOSE) ps -a

logs:
	$(COMPOSE) logs --follow --tail 100
