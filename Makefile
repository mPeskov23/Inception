# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: mpeskov <mpeskov@student.42.fr>            +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/09/20 19:26:00 by mpeskov           #+#    #+#              #
#    Updated: 2026/09/20 19:26:00 by mpeskov          #+#    #+#              #
#                                                                              #
# **************************************************************************** #

NAME        := inception
COMPOSE_DIR := ./srcs
COMPOSE_FILE:= $(COMPOSE_DIR)/docker-compose.yml
ENV_FILE    := $(COMPOSE_DIR)/.env
SECRETS_DIR := ./secrets

# Extract LOGIN and DATA_PATH from .env if present, otherwise default
LOGIN       ?= $(shell grep -E '^LOGIN=' $(ENV_FILE) 2>/dev/null | cut -d '=' -f2 || echo "mpeskov")
DOMAIN_NAME ?= $(shell grep -E '^DOMAIN_NAME=' $(ENV_FILE) 2>/dev/null | cut -d '=' -f2 || echo "$(LOGIN).42.fr")
DATA_PATH   ?= $(shell grep -E '^DATA_PATH=' $(ENV_FILE) 2>/dev/null | cut -d '=' -f2 || echo "/home/$(LOGIN)/data")

WP_DATA_DIR := $(DATA_PATH)/wordpress
DB_DATA_DIR := $(DATA_PATH)/mariadb

# Detect docker compose command (v2 'docker compose' or v1 'docker-compose')
DOCKER_COMPOSE := $(shell if docker compose version >/dev/null 2>&1; then echo "docker compose"; else echo "docker-compose"; fi)

# Colors
GREEN       := \033[0;32m
YELLOW      := \033[0;33m
RED         := \033[0;31m
BLUE        := \033[0;34m
NC          := \033[0m

.PHONY: all prepare hosts build up down start stop restart logs status clean fclean re help

all: hosts prepare build up
	@echo "$(GREEN)[✓] Inception stack is up and running!$(NC)"
	@echo "$(BLUE)Access WordPress:  https://$(DOMAIN_NAME)$(NC)"
	@echo "$(BLUE)Access Adminer:    https://$(DOMAIN_NAME)/adminer$(NC)"
	@echo "$(BLUE)Access Static App: https://$(DOMAIN_NAME)/static/$(NC)"
	@echo "$(BLUE)Access cAdvisor:   https://$(DOMAIN_NAME)/cadvisor/$(NC)"

hosts:
	@if ! grep -q "$(DOMAIN_NAME)" /etc/hosts; then \
		echo "$(YELLOW)[*] Adding $(DOMAIN_NAME) to /etc/hosts (requires sudo)...$(NC)"; \
		echo "127.0.0.1 $(DOMAIN_NAME)" | sudo tee -a /etc/hosts >/dev/null; \
		echo "$(GREEN)[✓] Added $(DOMAIN_NAME) to /etc/hosts.$(NC)"; \
	fi

prepare: hosts
	@echo "$(YELLOW)[*] Preparing host data directories and secrets...$(NC)"
	@mkdir -p $(WP_DATA_DIR) $(DB_DATA_DIR)
	@mkdir -p $(SECRETS_DIR)
	@if [ ! -f $(ENV_FILE) ]; then \
		echo "$(YELLOW)[*] Creating default .env from template...$(NC)"; \
		cp $(COMPOSE_DIR)/.env.example $(ENV_FILE); \
	fi
	@if [ ! -f $(SECRETS_DIR)/db_password.txt ]; then \
		echo "inception_db_password_42" > $(SECRETS_DIR)/db_password.txt; \
	fi
	@if [ ! -f $(SECRETS_DIR)/db_root_password.txt ]; then \
		echo "inception_root_password_42" > $(SECRETS_DIR)/db_root_password.txt; \
	fi
	@if [ ! -f $(SECRETS_DIR)/wp_admin_password.txt ]; then \
		echo "wp_admin_password_42" > $(SECRETS_DIR)/wp_admin_password.txt; \
	fi
	@if [ ! -f $(SECRETS_DIR)/wp_user_password.txt ]; then \
		echo "wp_user_password_42" > $(SECRETS_DIR)/wp_user_password.txt; \
	fi
	@if [ ! -f $(SECRETS_DIR)/ftp_password.txt ]; then \
		echo "ftp_password_42" > $(SECRETS_DIR)/ftp_password.txt; \
	fi

build: prepare
	@echo "$(YELLOW)[*] Building Docker images...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) build

up: prepare
	@echo "$(YELLOW)[*] Starting containers in detached mode...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) up -d

down:
	@echo "$(YELLOW)[*] Stopping containers...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) down

stop:
	@echo "$(YELLOW)[*] Pausing containers...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) stop

start:
	@echo "$(YELLOW)[*] Resuming containers...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) start

restart:
	@echo "$(YELLOW)[*] Restarting containers...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) restart

logs:
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) logs -f

status ps:
	@echo "$(BLUE)=== Container Status ===$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) ps
	@echo "\n$(BLUE)=== Volumes ===$(NC)"
	@docker volume ls --filter name=inception || true
	@echo "\n$(BLUE)=== Networks ===$(NC)"
	@docker network ls --filter name=inception || true

clean: down
	@echo "$(YELLOW)[*] Removing project networks and orphan containers...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) down --remove-orphans

fclean: clean
	@echo "$(RED)[!] Performing full cleanup (volumes, images, and data storage)...$(NC)"
	@$(DOCKER_COMPOSE) -f $(COMPOSE_FILE) down -v --rmi all --remove-orphans || true
	@docker system prune -af --volumes || true
	@if [ -d "$(DATA_PATH)" ]; then \
		echo "$(RED)[!] Purging host data directory: $(DATA_PATH)$(NC)"; \
		rm -rf $(DATA_PATH); \
	fi
	@echo "$(GREEN)[✓] Full cleanup completed successfully.$(NC)"

re: fclean all

help:
	@echo "Available targets:"
	@echo "  all      : Prepare directories, build images and start containers"
	@echo "  hosts    : Ensure DOMAIN_NAME is mapped in /etc/hosts"
	@echo "  build    : Build all Docker images"
	@echo "  up       : Start containers in background"
	@echo "  down     : Stop and remove containers"
	@echo "  status   : Display container, volume, and network status"
	@echo "  logs     : Follow logs of all containers"
	@echo "  clean    : Stop containers and clean network"
	@echo "  fclean   : Remove all containers, images, volumes, and host data"
	@echo "  re       : Full clean rebuild and launch"
