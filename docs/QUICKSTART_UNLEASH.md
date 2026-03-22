# 🚀 Quick Start - Unleash

Comece com Unleash em 5 minutos!

## 1️⃣ Iniciar Unleash

```bash
cd compose/unleash
docker-compose up -d
```

Aguarde 15 segundos e acesse: **http://localhost:3001**

## 2️⃣ Configurar Features Básicas

```bash
cd init
bash 01-setup-features.sh
```

Isso cria automaticamente:
- ✅ Projeto "call-center"
- ✅ Feature `nova-ui` (10% canary)
- ✅ Feature `sistema-agendamento` (50% canary)
- ✅ Feature `modo-manutencao` (kill-switch)

## 3️⃣ Verificar Dashboard

1. Abra http://localhost:3001
2. Clique em "call-center"
3. Veja os 3 features criados

## 4️⃣ React - Consumir no Frontend

### Instalar

```bash
npm install @unleash/proxy-client @unleash/proxy-client-react
```

### App.jsx

```javascript
import { FlagProvider } from '@unleash/proxy-client-react';
import { createClient } from '@unleash/proxy-client';

const client = createClient({
  url: 'http://localhost:3001',
  clientKey: 'default:development.unleash-insecure-frontend-api',
  appName: 'call-center-web',
});

export default function App() {
  return (
    <FlagProvider unleashClient={client} startClient={true}>
      <YourComponent />
    </FlagProvider>
  );
}
```

### Usar em Componentes

```javascript
import { useFeatureIsOn } from '@unleash/proxy-client-react';

export function Dashboard() {
  const isNovaUIEnabled = useFeatureIsOn('nova-ui');
  
  return (
    <>
      {isNovaUIEnabled ? <NovaUI /> : <UIAntiga />}
    </>
  );
}
```

## 5️⃣ Verificar via API

```bash
# Listar features
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/client/features | jq

# Avaliar feature com contexto
curl -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/client/evaluate \
  -d '{
    "features": ["nova-ui"],
    "context": {
      "userId": "user-123",
      "properties": {
        "ambiente": "prod"
      }
    }
  }' | jq
```

## 🎯 Próximos Passos

1. **Criar novo feature**
   - Admin UI → "New Feature"
   - Nome: `meu-feature`
   - Clique em "Create feature"

2. **Ativar para 25% dos usuários**
   - Clique em "Strategies"
   - "Add strategy" → "Flexible Rollout"
   - Rollout: 25%
   - Stickiness: userId
   - Click "Create strategy"

3. **Segmentar por contexto**
   - "Add constraint"
   - Context: "type-user"
   - Operator: "IN"
   - Values: "admin,supervisor"

4. **Monitorar**
   - Dashboard → "Metrics"
   - Veja quantos usuários viram seu feature

## 📊 Arquitetura

```
┌─────────────────────────┐
│   Frontend (React)      │
│ useFeatureIsOn('nova-ui')
└────────────┬────────────┘
             │ HTTP
             ▼
┌─────────────────────────┐
│ Unleash Server (3001)   │
│ - Feature Toggles       │
│ - Canary Logic          │
└────────────┬────────────┘
             │ JDBC
             ▼
┌─────────────────────────┐
│ PostgreSQL (5432)       │
│ - Armazena configs      │
└─────────────────────────┘
```

## 🔗 Links Úteis

- **Admin**: http://localhost:3001
- **API Docs**: http://localhost:3001/api
- **Database**: localhost:5432 (unleash/unleash_password)
- **Docs Oficial**: https://docs.getunleash.io

## ⏹️ Parar

```bash
docker-compose down
```

## 🐛 Problemas?

### "Connection refused"
```bash
# Verificar se está rodando
docker-compose ps

# Ver logs
docker-compose logs unleash
```

### "Token rejected"
- Token padrão: `*:development.unleash-insecure-frontend-api`
- Copiar exatamente como está!

### Limpar tudo
```bash
docker-compose down -v
docker-compose up -d
```

---

**Veja [UNLEASH_FRONTEND.md](UNLEASH_FRONTEND.md) para guia completo!**
