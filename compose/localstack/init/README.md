# Scripts de Inicialização do LocalStack

Estes scripts configuram automaticamente a infraestrutura do LocalStack quando o container é iniciado.

## 📂 Estrutura

- `01-setup-infrastructure.sh` - Script principal de configuração
- `config.sh` - Arquivo de configuração centralizado com variáveis reutilizáveis

## ⚙️ Como Funciona

Os scripts são executados automaticamente pelo LocalStack através do volume montado:
```yaml
volumes:
  - "./init:/etc/localstack/init/ready.d"
```

Quando o LocalStack está pronto, executa todos os scripts `.sh` no diretório `ready.d/` em ordem alfabética.

## 🔧 Configuração (config.sh)

Centraliza todas as configurações em um único arquivo:

```bash
# Credenciais AWS
AWS_REGION="us-east-1"
AWS_ACCESS_KEY_ID="test"
AWS_SECRET_ACCESS_KEY="test"

# Bucket único + subdiretórios
MAIN_BUCKET="mfe-apps"
MICROFRONTENDS=(
  "root"
  "shell"
  "call-center"
  "call-center-legacy"
)

# CloudFront
TTL_CACHE=3600
```

### Editar Configurações

Abra `config.sh` para customizar:

```bash
# Adicionar novo subdiretório de MFE
MICROFRONTENDS+=("new-mfe")

# Mudar TTL do cache
TTL_CACHE=7200

# Adicionar nova região
AWS_REGION="eu-west-1"
```

## 🛠️ O Que é Configurado Automaticamente

### 1. **S3 (Bucket Único)**

Bucket principal criado automaticamente:
- `mfe-apps`

Subdiretórios criados para cada microfrontend:
- `root/` - Microfrontend Root
- `shell/` - Microfrontend Shell
- `call-center/` - Microfrontend Call Center
- `call-center-legacy/` - Microfrontend Call Center Legacy

O bucket é configurado com:
- ✅ CORS habilitado
- ✅ Website hosting (`root/index.html` como padrão)
- ✅ Políticas públicas de leitura (desenvolvimento)
- ✅ Headers otimizados

### 2. **CloudFront Distribution**

Uma distribuição CloudFront para o bucket principal:
- 🚀 Cache configurado com TTL customizável
- 📦 Compressão automática habilitada
- 🔄 Fallback para index.html (suporte SPA)
- 🌐 CORS headers configurados

### 3. **Route53 DNS**

Zona hospedada para `microfrontend.local`:
- `root.microfrontend.local`
- `shell.microfrontend.local`
- `call-center.microfrontend.local`
- `call-center-legacy.microfrontend.local`

## 📝 Personalização

### Adicionar Novo Microfrontend

**1. Edite `config.sh`:**
```bash
MICROFRONTENDS=(
  "root"
  "shell"
  "call-center"
  "call-center-legacy"
  "new-app"  # Adicione aqui
)
```

**2. Reinicie LocalStack:**
```bash
cd ..
docker-compose restart localstack
```

### Customizar CloudFront

Edite `01-setup-infrastructure.sh` e modifique parâmetros de cache, compressão, etc.

### Adicionar Novo Serviço AWS

Expanda `01-setup-infrastructure.sh` com novas funções:

```bash
# Exemplo: Criar DynamoDB Table
setup_dynamodb() {
  awslocal dynamodb create-table \
    --table-name MyTable \
    --attribute-definitions AttributeName=id,AttributeType=S \
    --key-schema AttributeName=id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST
}

# Chamar no final do script
setup_dynamodb
```

## 🔍 Verificação

Após o LocalStack iniciar, verifique recursos criados:

```bash
# Listar buckets S3
awslocal s3 ls

# Listar distribuições CloudFront
awslocal cloudfront list-distributions

# Listar zonas DNS  
awslocal route53 list-hosted-zones

# Health check
curl http://localhost:4566/_localstack/health
```

## 🔄 Re-executar Scripts

Para executar manualmente:

```bash
# Conectar ao container
docker-compose exec localstack bash

# Executar script
cd /etc/localstack/init/ready.d
source config.sh
bash 01-setup-infrastructure.sh
```

## 📊 Debugging

Ver logs de execução:
```bash
docker-compose logs -f localstack

# Procurar erros
docker-compose logs localstack | grep -i error
```

## 🌐 Acessar Recursos

- **S3**: `http://localhost:4566/mfe-apps/<mfe-subdir>/`
- **CloudFront**: Via IDs retornados pelo script
- **Route53**: Registros DNS resolvem para `127.0.0.1:4566`

## 💾 Dados Persistidos

- Dados salvos em: `compose/localstack/localstack-data/`
- Configurado no `docker-compose.yml` com volume nomeado
- Remover: `docker-compose down -v`

## 📌 Notas Importantes

- ⏱️ Scripts aguardam ~30s para LocalStack estar pronto
- 🔤 Ordem alfabética de execução (01-, 02-, etc)
- 🌍 Padrão: região `us-east-1`
- 🔑 Credenciais: `test`/`test` (desenvolvimento)

## 🧪 Exemplo: Criar Novo Script

Crie `02-setup-additional.sh`:

```bash
#!/bin/bash

source config.sh

echo "Configurando recursos adicionais..."

# Seu código aqui
awslocal s3 mb s3://extra-bucket

echo "✓ Concluído!"
```

Permissão de execução:
```bash
chmod +x 02-setup-additional.sh
```

Reiniciar LocalStack:
```bash
docker-compose restart localstack
```

---

**Última atualização**: Março 2026
