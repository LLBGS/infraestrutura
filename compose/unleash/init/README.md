# 🚀 Scripts de Inicialização - Unleash

Scripts para configuração automatizada do Unleash na inicialização.

## 📋 Scripts Disponíveis

### 01-setup-features.sh
Configura a estrutura básica de features, estratégias canary e context fields.

#### O que faz:

1. **Cria Projeto**
   - Nome: "call-center"
   - Descrição: Projeto de Call Center com Feature Toggles e Canary Deployments

2. **Cria Features**
   - `nova-ui` - Ativa nova interface (10% canary)
   - `sistema-agendamento` - Novo sistema de agendamento (50% canary)
   - `modo-manutencao` - Kill-switch para manutenção

3. **Configura Context Fields**
   - `ambiente` - Ambiente da aplicação (prod, staging, dev)
   - `departamento` - Departamento do usuário
   - `tipo-usuario` - Tipo de usuário (agente, supervisor, admin)
   - `regiao` - Região geográfica

#### Como usar:

```bash
cd compose/unleash/init
bash 01-setup-features.sh
```

Ou via Makefile:

```bash
make unleash-setup
```

## 📝 config.sh

Arquivo com variáveis de configuração centralizadas:

```bash
# Conexão Unleash
UNLEASH_URL="http://localhost:3001"
UNLEASH_ADMIN_TOKEN="*:development.unleash-insecure-frontend-api"

# Base de Dados
POSTGRES_USER="unleash"
POSTGRES_PASSWORD="unleash_password"
POSTGRES_DB="unleash"

# Rede
UNLEASH_DB_IP="172.25.0.40"
UNLEASH_SERVER_IP="172.25.0.41"
```

**Modificar aqui ao customizar a infraestrutura!**

## 🔧 Executar manualmente

Se você quiser criar features individuais:

```bash
# Listar features existentes
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/projects/call-center/features

# Criar novo feature
curl -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/projects/call-center/features \
  -d '{
    "name": "meu-feature",
    "type": "release",
    "description": "Meu novo feature"
  }'

# Adicionar estratégia canary
curl -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/projects/call-center/features/meu-feature/strategies \
  -d '{
    "name": "flexibleRollout",
    "parameters": {
      "rollout": "25",
      "stickiness": "userId"
    }
  }'
```

## 💡 Exemplos de Estratégias

### Rollout Gradual (10%)
```bash
"name": "flexibleRollout",
"parameters": {
  "rollout": "10",
  "stickiness": "userId"
}
```

### Apenas Admins
```bash
"name": "userWithId",
"parameters": {
  "userIds": "admin-1,admin-2,admin-3"
}
```

### Apenas em Produção
```bash
"name": "userWithId",
"constraints": [{
  "contextName": "ambiente",
  "operator": "IN",
  "values": ["prod"]
}]
```

### Combinar Condições
```bash
"constraints": [
  {
    "contextName": "tipo-usuario",
    "operator": "IN",
    "values": ["admin", "supervisor"]
  },
  {
    "contextName": "ambiente",
    "operator": "IN",
    "values": ["prod", "staging"]
  }
]
```

## 📊 Verificar Status

```bash
# Health check
curl http://localhost:3001/health

# Informações do servidor
curl http://localhost:3001/api/admin/features | jq

# Features do projeto
curl -H "Authorization: *:development.unleash-insecure-frontend-api" \
  http://localhost:3001/api/admin/projects/call-center/features | jq
```

## 🐛 Troubleshooting

### "Connection refused"
- Verificar se Unleash está running: `docker-compose ps`
- Ver logs: `docker-compose logs unleash`

### "Token rejected"
- Token padrão é: `*:development.unleash-insecure-frontend-api`
- Verificar header Authorization

### Database não conecta
- Verificar IP: `docker network inspect kafka_network`
- Testar conexão: `psql -h unleash-db -U unleash -d unleash`

## 🔄 Sincronizar Múltiplos Ambientes

Para sincronizar features entre ambientes:

```bash
# Exportar de um ambiente
curl -H "Authorization: TOKEN" \
  http://source-unleash:3001/api/admin/projects/call-center/features \
  > features-backup.json

# Importar em outro
while IFS= read -r feature; do
  curl -X POST \
    -H "Authorization: NEW_TOKEN" \
    -H "Content-Type: application/json" \
    http://target-unleash:3001/api/admin/projects/call-center/features \
    -d "$feature"
done < features-backup.json
```

## 📚 Documentação Oficial

- Estratégias: https://docs.getunleash.io/reference/strategy
- Constraints: https://docs.getunleash.io/reference/strategy-constraints
- API: https://docs.getunleash.io/reference/api/admin
