#!/bin/bash

# Configurações globais para infraestrutura de microfrontend

# Região AWS
export AWS_REGION="us-east-1"
export AWS_DEFAULT_REGION="us-east-1"
export AWS_ACCESS_KEY_ID="test"
export AWS_SECRET_ACCESS_KEY="test"

# Domínio base
export BASE_DOMAIN="microfrontend.local"

# Endpoint do LocalStack
export LOCALSTACK_ENDPOINT="http://localhost:4566"

# Bucket único para todos os microfrontends
export MAIN_BUCKET="mfe-apps"

# Lista de subdiretórios de microfrontends dentro do bucket único
export MICROFRONTENDS=(
  "root"
  "shell"
  "call-center"
  "call-center-legacy"
)

# Configurações de CloudFront
export CF_DEFAULT_TTL=86400
export CF_MAX_TTL=31536000
export CF_MIN_TTL=0

# Configurações de Route53
export ROUTE53_TTL=300

echo "Configurações carregadas com sucesso!"
