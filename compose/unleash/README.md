# 🎯 Unleash - Feature Toggle & Canary Platform

Infraestrutura completa com Unleash para gerenciamento de feature toggles e canary deployments.

## 📦 Serviços Incluídos

### Unleash (unleash.yml / docker-compose.yml)

#### Unleash Server - 172.25.0.41:3001
- **Porta**: 3001
- **Acesso**: http://localhost:3001
- **API Admin**: http://localhost:3001/api/admin
- **API Client**: http://localhost:3001/api/client
- **Token Admin**: `*:development.unleash-insecure-frontend-api`

#### PostgreSQL - 172.25.0.40:5432
- **Host**: unleash-db
- **Port**: 5432
- **Database**: unleash
- **User**: unleash
- **Password**: unleash_password

## 🚀 Iniciando

### 1. Criar a rede Docker (se ainda não existir)

```bash
docker network create kafka_network
```

### 2. Iniciar Unleash

```bash
cd compose/unleash
docker-compose up -d
```

### 3. Aguardar inicialização

```bash
# Verificar saúde
curl http://localhost:3001/health
```

### 4. Executar script de configuração (opcional)

```bash
cd init
bash 01-setup-features.sh
```

Isso criará automaticamente:
- ✅ Projeto "call-center"
- ✅ Feature toggles de exemplo
- ✅ Estratégias canary (10%, 50%)
- ✅ Context fields personalizados

## 📊 Feature Toggles Padrão

### nova-ui
- **Tipo**: Release
- **Descrição**: Ativa nova interface
- **Canary**: 10% dos usuários
- **Stickiness**: userId

### sistema-agendamento
- **Tipo**: Release
- **Descrição**: Novo sistema de agendamento
- **Canary**: 50% dos usuários
- **Stickiness**: userId

### modo-manutencao
- **Tipo**: Kill-switch
- **Descrição**: Desativa aplicação em manutenção
- **Status**: Desativado por padrão

## 🔗 Consumir no Frontend

### Opção 1: JavaScript SDK (Recomendado)

```bash
npm install @unleash/proxy-client
```

```javascript
import { createClient } from '@unleash/proxy-client';

const client = createClient({
  url: 'http://localhost:3001/proxy',
  clientKey: 'default:development.unleash-insecure-frontend-api',
  appName: 'call-center-web',
});

// Aguardar que o cliente esteja pronto
await client.start();

// Verificar feature toggle
if (client.isEnabled('nova-ui')) {
  // Carregar nova interface
}

// Verificar canary com contexto
const isEnabled = client.isEnabled('sistema-agendamento', {
  userId: 'user-123',
  properties: {
    ambiente: 'prod',
    tipo-usuario: 'agente',
  },
});
```

### Opção 2: API REST

```bash
# Listar todos os features
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/client/features

# Avaliar feature com contexto
curl -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/client/evaluate \
  -d '{
    "features": ["nova-ui", "sistema-agendamento"],
    "context": {
      "userId": "user-123",
      "properties": {
        "ambiente": "prod"
      }
    }
  }'
```

### Opção 3: Proxy (Caso CORS)

```javascript
// Frontend (sem token secreto exposto)
fetch('http://localhost:3001/proxy/client/features', {
  headers: {
    'Authorization': 'default:development.unleash-insecure-frontend-api',
  },
})
  .then(r => r.json())
  .then(features => {
    console.log(features);
  });
```

## 🎭 Context Fields Disponíveis

Utilize esses campos ao avaliar features:

```javascript
{
  userId: "user-123",           // Identificação única do usuário
  properties: {
    ambiente: "prod",           // Ambiente: prod, staging, dev
    departamento: "vendas",     // Departamento do usuário
    "tipo-usuario": "agente",   // agente, supervisor, admin
    regiao: "sul"               // Região geográfica
  }
}
```

## 📋 Admin UI

Acesse http://localhost:3001 para:
- ✅ Criar novos feature toggles
- ✅ Configurar estratégias de rollout
- ✅ Definir variantes (A/B testing)
- ✅ Ver métricas e impressões
- ✅ Gerenciar API tokens

### Credenciais

- **Modo**: Open (sem autenticação em desenvolvimento)
- **Em Produção**: Configure OAuth2 ou OIDC

## 🔐 Segurança em Produção

Para ambiente de produção, altere:

```yaml
# docker-compose.yml
environment:
  ADMIN_AUTHENTICATION: custom  # Usar autenticação
  AUTH_TYPE: oauth             # OAuth2, OIDC, SAML
  AUTH_ISSUER: https://your-idp.com
```

E regenere tokens seguros:

```bash
# Dentro do container
docker exec unleash npm run generate-api-token
```

## 🔧 Endpoints Úteis

| Endpoint | Método | Descrição |
|----------|--------|-----------|
| `/health` | GET | Health check |
| `/api/client/features` | GET | Listar features |
| `/api/client/evaluate` | POST | Avaliar feature |
| `/api/admin/projects` | GET | Listar projetos |
| `/api/admin/projects/:id/features` | POST | Criar feature |
| `/api/admin/metrics` | GET | Métricas |

## 📚 Parar & Limpar

```bash
# Parar containers (manter dados)
docker-compose stop

# Remover containers (manter dados)
docker-compose down

# Remover tudo (including dados)
docker-compose down -v
```

## 🐛 Troubleshooting

### "Connection refused"
```bash
# Verificar se é está em execução
docker-compose ps

# Ver logs
docker-compose logs -f unleash
```

### Database error
```bash
# Reiniciar database
docker-compose down unleash-db
docker-compose up -d unleash-db
docker-compose up -d unleash
```

### Limpar cache
```bash
docker-compose down
docker volume rm compose_unleash_db_data
docker-compose up -d
```

## 📖 Documentação Oficial

- Unleash: https://docs.getunleash.io
- JavaScript SDK: https://github.com/Unleash/proxy-client-js
- API Client: https://docs.getunleash.io/reference/api/admin
- Estratégias: https://docs.getunleash.io/reference/strategy-constraints

## 🔄 Integração com Applicações

### Backend (Node.js)

```bash
npm install unleash-client
```

```javascript
const { initialize } = require('unleash-client');

const unleash = initialize({
  url: 'http://localhost:3001/api',
  appName: 'call-center-api',
  customHttpOptions: {
    headers: {
      'Authorization': '*:development.unleash-insecure-frontend-api',
    },
  },
});

unleash.on('ready', () => {
  if (unleash.isEnabled('nova-ui')) {
    // Lógica
  }
});
```

### React Hook

```javascript
import { useFeature } from '@unleash/proxy-client-react';

export function MeuComponente() {
  const { isEnabled, loading } = useFeature('nova-ui');
  
  if (loading) return <div>Carregando...</div>;
  
  return isEnabled ? <NovaUI /> : <UIAntiga />;
}
```

## 💡 Casos de Uso

### 1. Rollout Gradual
```
nova-ui: 10% → 25% → 50% → 100%
```

### 2. A/B Testing
```
Variante A: 50% dos usuários
Variante B: 50% dos usuários
```

### 3. Kill Switch
```
modo-manutencao: ON/OFF instantâneo
```

### 4. Segmentação por Contexto
```
if (ambiente === 'prod' && tipo-usuario === 'admin') {
  // Ativar feature para admins em prod
}
```
