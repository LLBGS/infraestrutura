#!/bin/bash

# =============================================================================
# Configuração Centralizada - Unleash
# =============================================================================

# Unleash Server
export UNLEASH_URL="${UNLEASH_URL:-http://localhost:3001}"
export UNLEASH_ADMIN_TOKEN="${UNLEASH_ADMIN_TOKEN:-*:dev.backend-token-change-me}"
export UNLEASH_ADMIN_USERNAME="${UNLEASH_ADMIN_USERNAME:-admin}"
export UNLEASH_ADMIN_PASSWORD="${UNLEASH_ADMIN_PASSWORD:-local-dev-unleash-admin-pass-change-me}"

# Database
export POSTGRES_USER="${POSTGRES_USER:-unleash}"
export POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-local-dev-unleash-db-pass-change-me}"
export POSTGRES_DB="${POSTGRES_DB:-unleash}"
export POSTGRES_HOST="${POSTGRES_HOST:-unleash-db}"
export POSTGRES_PORT="${POSTGRES_PORT:-5432}"

# Projeto Padrão
export UNLEASH_PROJECT="default"
export UNLEASH_ENVIRONMENT="development"

# Logging
export LOG_LEVEL="info"

# Rede Docker
export NETWORK_NAME="kafka_network"
export UNLEASH_DB_IP="172.25.0.40"
export UNLEASH_SERVER_IP="172.25.0.41"
