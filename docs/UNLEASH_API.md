# 🔌 API Reference - Unleash

Endpoints úteis da API do Unleash para integração.

## 📋 Índice

1. [Client API (Frontend)](#client-api-frontend)
2. [Admin API (Backend)](#admin-api-backend)
3. [Exemplos de Respostas](#exemplos-de-respostas)
4. [Curl Scripts](#curl-scripts)

---

## 🌐 Client API (Frontend)

### Base URL
```
http://localhost:3001/api/client
```

### Headers Necessários
```bash
Authorization: default:development.unleash-insecure-frontend-api
Content-Type: application/json
```

---

## 📍 GET /api/client/features

Lista todos os features em formato otimizado para cliente.

### Request

```bash
curl -H "Authorization: default:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/client/features
```

### Response

```json
{
  "version": 1,
  "features": [
    {
      "name": "nova-ui",
      "type": "release",
      "enabled": true,
      "strategies": [
        {
          "id": "abc123",
          "name": "flexibleRollout",
          "constraints": [],
          "parameters": {
            "rollout": "10",
            "stickiness": "userId"
          }
        }
      ],
      "variants": [],
      "impressionData": true
    },
    {
      "name": "sistema-agendamento",
      "type": "release",
      "enabled": true,
      "strategies": [
        {
          "name": "flexibleRollout",
          "parameters": {
            "rollout": "50",
            "stickiness": "userId"
          }
        }
      ],
      "variants": [],
      "impressionData": true
    }
  ]
}
```

---

## 📍 POST /api/client/evaluate

Avalia um conjunto de features com contexto específico.

### Request

```bash
curl -X POST \
  -H "Authorization: default:development.unleash-insecure-frontend-api" \
  -H "Content-Type: application/json" \
  http://localhost:3001/api/client/evaluate \
  -d '{
    "features": ["nova-ui", "sistema-agendamento"],
    "context": {
      "userId": "user-123",
      "sessionId": "session-456",
      "environment": "prod",
      "properties": {
        "ambiente": "prod",
        "departamento": "vendas",
        "tipo-usuario": "agente",
        "regiao": "sul"
      }
    }
  }'
```

### Response

```json
{
  "features": {
    "nova-ui": {
      "name": "nova-ui",
      "type": "release",
      "enabled": true,
      "variant": {
        "name": "disabled",
        "enabled": false
      }
    },
    "sistema-agendamento": {
      "name": "sistema-agendamento",
      "type": "release",
      "enabled": false,
      "variant": {
        "name": "disabled",
        "enabled": false
      }
    }
  }
}
```

---

## 🔐 Admin API (Backend)

### Base URL
```
http://localhost:3001/api/admin
```

### Headers Necessários
```bash
Authorization: *:development.unleash-insecure-frontend-api
Content-Type: application/json
```

---

## 📍 GET /api/admin/features

Lista todos os features com detalhes completos.

```bash
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/features | jq
```

---

## 📍 POST /api/admin/features

Criar novo feature toggle.

### Request

```bash
curl -X POST \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  -H "Content-Type: application/json" \
  http://localhost:3001/api/admin/features \
  -d '{
    "name": "meu-feature",
    "type": "release",
    "description": "Descrição do meu feature",
    "impressionData": true
  }'
```

### Types

- `release` - Feature toggle normal
- `experiment` - Para A/B testing
- `kill-switch` - Para desativar instantaneamente
- `permission` - Para controle de acesso

---

## 📍 GET /api/admin/projects

Lista todos os projetos (namespaces).

```bash
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/projects | jq
```

---

## 📍 POST /api/admin/projects

Criar novo projeto.

### Request

```bash
curl -X POST \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  -H "Content-Type: application/json" \
  http://localhost:3001/api/admin/projects \
  -d '{
    "id": "meu-projeto",
    "name": "Meu Projeto",
    "description": "Descrição do projeto"
  }'
```

---

## 📍 POST /api/admin/projects/:projectId/features/:featureName/strategies

Adicionar estratégia a um feature.

### Request

```bash
curl -X POST \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  -H "Content-Type: application/json" \
  http://localhost:3001/api/admin/projects/call-center/features/nova-ui/strategies \
  -d '{
    "name": "flexibleRollout",
    "parameters": {
      "rollout": "25",
      "stickiness": "userId"
    },
    "constraints": [
      {
        "contextName": "ambiente",
        "operator": "IN",
        "values": ["prod"]
      }
    ]
  }'
```

---

## 📍 PUT /api/admin/features/:featureName

Atualizar feature.

### Request

```bash
curl -X PUT \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  -H "Content-Type: application/json" \
  http://localhost:3001/api/admin/features/meu-feature \
  -d '{
    "description": "Nova descrição",
    "type": "release"
  }'
```

---

## 📍 POST /api/admin/features/:featureName/on

Ativar feature (100% rollout).

```bash
curl -X POST \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/features/meu-feature/on
```

---

## 📍 POST /api/admin/features/:featureName/off

Desativar feature.

```bash
curl -X POST \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/features/meu-feature/off
```

---

## 📍 POST /api/admin/features/:featureName/variants

Criar variante (para A/B testing).

### Request

```bash
curl -X POST \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  -H "Content-Type: application/json" \
  http://localhost:3001/api/admin/features/checkout/variants \
  -d '{
    "name": "treatment-a",
    "type": "json",
    "weight": 50,
    "weightType": "percentage",
    "payload": {
      "type": "json",
      "value": "{\"color\": \"blue\", \"layout\": \"modern\"}"
    }
  }'
```

---

## 📍 GET /api/admin/metrics

Ver métricas de uso.

```bash
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/metrics | jq
```

Response mostra:
- Features mais usados
- Taxas de ativação
- Histórico de variantes

---

## 📍 GET /health

Health check (sem autenticação).

```bash
curl http://localhost:3001/health
```

Response:

```json
{
  "state": "READY",
  "checks": {
    "database": "ok"
  }
}
```

---

## 📋 Exemplos de Respostas

### Feature Simples

```json
{
  "id": 1,
  "name": "nova-ui",
  "type": "release",
  "enabled": true,
  "archived": false,
  "description": "Nova interface do usuário",
  "impressionData": true,
  "createdAt": "2024-03-15T10:30:00Z",
  "lastSeenAt": "2024-03-20T14:45:00Z",
  "strategies": [
    {
      "id": "a1b2c3",
      "name": "flexibleRollout",
      "parameters": {
        "rollout": "10",
        "stickiness": "userId"
      },
      "constraints": [],
      "segments": []
    }
  ],
  "variants": [],
  "tags": [
    {
      "type": "feature-release",
      "value": "v2.1.0"
    }
  ]
}
```

### Feature com Variante

```json
{
  "name": "checkout-flow",
  "type": "experiment",
  "strategies": [
    {
      "name": "flexibleRollout",
      "parameters": { "rollout": "100" }
    }
  ],
  "variants": [
    {
      "name": "control",
      "type": "json",
      "weight": 333,
      "payload": { "type": "json", "value": "{}" }
    },
    {
      "name": "treatment-a",
      "type": "json",
      "weight": 333,
      "payload": { 
        "type": "json", 
        "value": "{\"color\":\"blue\"}"
      }
    },
    {
      "name": "treatment-b",
      "type": "json",
      "weight": 334,
      "payload": { 
        "type": "json", 
        "value": "{\"color\":\"green\"}"
      }
    }
  ]
}
```

---

## 🔧 Curl Scripts

### Resetar para Estado Inicial

```bash
#!/bin/bash

TOKEN="*:development.unleash-insecure-frontend-api"
BASE_URL="http://localhost:3001/api/admin"

# Desativar todos os features
curl -X POST \
  -H "Authorization: $TOKEN" \
  $BASE_URL/features/nova-ui/off

curl -X POST \
  -H "Authorization: $TOKEN" \
  $BASE_URL/features/sistema-agendamento/off

curl -X POST \
  -H "Authorization: $TOKEN" \
  $BASE_URL/features/modo-manutencao/off

echo "✅ Todos os features desativados"
```

### Ativar Canary Progressivo

```bash
#!/bin/bash

TOKEN="*:development.unleash-insecure-frontend-api"
BASE_URL="http://localhost:3001/api/admin"
FEATURE="meu-feature"

for rollout in 5 10 25 50 100; do
  echo "Ativando com rollout $rollout%..."
  
  curl -X PUT \
    -H "Authorization: $TOKEN" \
    -H "Content-Type: application/json" \
    $BASE_URL/projects/call-center/features/$FEATURE/strategies/strategy-id \
    -d "{
      \"name\": \"flexibleRollout\",
      \"parameters\": {
        \"rollout\": \"$rollout\",
        \"stickiness\": \"userId\"
      }
    }"
  
  read -p "Pressione Enter para continuar..."
done

echo "✅ Canary deployment concluído!"
```

---

## 📚 Referências

- [Unleash API Docs](https://docs.getunleash.io/reference/api/admin)
- [Feature Toggle Patterns](https://martinfowler.com/articles/feature-toggles.html)
- [Canary Deployments](https://aws.amazon.com/builders/stories/canary-deployments/)
