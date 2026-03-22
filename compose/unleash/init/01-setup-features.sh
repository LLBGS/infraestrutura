#!/bin/bash

# =============================================================================
# Unleash Initialization Script
# Configura Feature Toggles e Canary Deployments básicos
# =============================================================================

set -e

source ./config.sh

COOKIE_JAR="/tmp/unleash-session-cookie.txt"

echo "🚀 Inicializando Unleash..."
echo "   Admin User: ${UNLEASH_ADMIN_USERNAME}"
echo "   URL Base: ${UNLEASH_URL}"

# Aguardar Unleash ficar pronto
echo "⏳ Aguardando Unleash estar pronto..."
for i in {1..30}; do
    if curl -s "${UNLEASH_URL}/health" > /dev/null 2>&1; then
        echo "✅ Unleash pronto!"
        break
    fi
    echo "   Tentativa $i/30..."
    sleep 2
done

echo "🔐 Autenticando sessão admin..."
curl -fsS -X POST \
  "${UNLEASH_URL}/auth/simple/login" \
  -H "Content-Type: application/json" \
  -c "${COOKIE_JAR}" \
  -d "{\"username\":\"${UNLEASH_ADMIN_USERNAME}\",\"password\":\"${UNLEASH_ADMIN_PASSWORD}\"}" \
  > /dev/null

echo "📦 Usando projeto '${UNLEASH_PROJECT}'..."

# ============================================================================
# Feature Toggle #1: Nova UI
# ============================================================================
echo "🎛️  Configurando Feature Toggle: nova-ui"
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "nova-ui",
    "type": "release",
    "description": "Ativa nova interface do usuário para o Call Center",
    "impressionData": true
  }' \
  2>/dev/null || echo "   ℹ️  Feature pode já existir"

# Criar estratégia canary para nova-ui (10% de tráfego)
echo "🎯 Configurando estratégia canary para nova-ui (10%)..."
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features/nova-ui/environments/${UNLEASH_ENVIRONMENT}/strategies" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "flexibleRollout",
    "parameters": {
      "rollout": "10",
      "stickiness": "userId",
      "groupId": "nova-ui"
    },
    "constraints": []
  }' \
  2>/dev/null || echo "   ℹ️  Estratégia pode já existir"

# ============================================================================
# Feature Toggle #2: Sistema de Agendamento
# ============================================================================
echo "🎛️  Configurando Feature Toggle: sistema-agendamento"
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "sistema-agendamento",
    "type": "release",
    "description": "Novo sistema de agendamento com integração de calendário",
    "impressionData": true
  }' \
  2>/dev/null || echo "   ℹ️  Feature pode já existir"

# Criar estratégia canary para sistema-agendamento (50% de tráfego)
echo "🎯 Configurando estratégia canary para sistema-agendamento (50%)..."
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features/sistema-agendamento/environments/${UNLEASH_ENVIRONMENT}/strategies" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "flexibleRollout",
    "parameters": {
      "rollout": "50",
      "stickiness": "userId",
      "groupId": "sistema-agendamento"
    },
    "constraints": []
  }' \
  2>/dev/null || echo "   ℹ️  Estratégia pode já existir"

# ============================================================================
# Feature Toggle #3: Modo Manutenção
# ============================================================================
echo "🎛️  Configurando Feature Toggle: modo-manutencao"
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "modo-manutencao",
    "type": "kill-switch",
    "description": "Ativa modo de manutenção da aplicação",
    "enabled": false,
    "impressionData": true
  }' \
  2>/dev/null || echo "   ℹ️  Feature pode já existir"

# ============================================================================
# Feature Toggle #4: Allow List Frontend
# ============================================================================
echo "🎛️  Configurando Feature Toggle: componente-allow-list"
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "componente-allow-list",
    "type": "release",
    "description": "Controla renderização de componente frontend por allow list de usuários",
    "impressionData": true
  }' \
  2>/dev/null || echo "   ℹ️  Feature pode já existir"

echo "🎯 Configurando allow list de usuários para componente-allow-list..."
curl -X POST \
  "${UNLEASH_URL}/api/admin/projects/${UNLEASH_PROJECT}/features/componente-allow-list/environments/${UNLEASH_ENVIRONMENT}/strategies" \
  -H "Content-Type: application/json" \
  -b "${COOKIE_JAR}" \
  -d '{
    "name": "userWithId",
    "parameters": {
      "userIds": "agente-001,supervisor-002,admin-003"
    },
    "constraints": []
  }' \
  2>/dev/null || echo "   ℹ️  Estratégia pode já existir"

# ============================================================================
# Context Fields - Configurar campos de contexto personalizados
# ============================================================================
echo "📋 Configurando Context Fields..."

declare -a CONTEXT_FIELDS=(
  "ambiente:string:Ambiente da aplicação (prod, staging, dev)"
  "departamento:string:Departamento do usuário"
  "tipo-usuario:string:Tipo de usuário (agente, supervisor, admin)"
  "regiao:string:Região geográfica"
)

for field in "${CONTEXT_FIELDS[@]}"; do
  IFS=':' read -r name type description <<< "$field"
  echo "  📝 Adicionando campo: $name"
  curl -X POST \
    "${UNLEASH_URL}/api/admin/context" \
    -H "Content-Type: application/json" \
    -b "${COOKIE_JAR}" \
    -d "{
      \"name\": \"$name\",
      \"description\": \"$description\",
      \"legalValues\": [],
      \"stickiness\": false
    }" \
    2>/dev/null || echo "     ℹ️  Campo pode já existir"
done

# ============================================================================
# Log de Sucesso
# ============================================================================
echo ""

rm -f "${COOKIE_JAR}"
echo "✅ Inicialização concluída!"
echo ""
echo "📊 Próximos passos:"
echo "   1. Acesse: ${UNLEASH_URL}"
echo "   2. Navegue até o projeto '${UNLEASH_PROJECT}'"
echo "   3. Veja os feature toggles criados:"
echo "      - nova-ui (10% canary)"
echo "      - sistema-agendamento (50% canary)"
echo "      - modo-manutencao (kill-switch)"
echo "      - componente-allow-list (userWithId: agente-001, supervisor-002, admin-003)"
echo ""
echo "🔗 Para o Frontend consumir:"
echo "   - SDK JavaScript: npm install @unleash/proxy-client"
echo "   - API REST: GET ${UNLEASH_URL}/api/client/features"
echo ""
