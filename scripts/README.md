# 🛠️ Scripts Utilitários

Conjunto de scripts helper para gerenciar, usar e testar a infraestrutura do LocalStack.

## 📋 Scripts Disponíveis

### localstack-helper.sh

Principal script para gerenciar recursos do LocalStack.

#### Instalação de Dependências

```bash
# AWS CLI Local (recomendado)
pip install awscli-local

# Ou apenas AWS CLI padrão
pip install awscli
```

#### Comandos Disponíveis

```bash
# Ver status do LocalStack
./localstack-helper.sh status

# Listar buckets S3
./localstack-helper.sh buckets

# Listar distribuições CloudFront
./localstack-helper.sh distributions

# Listar registros DNS
./localstack-helper.sh dns

# Ver todas as URLs
./localstack-helper.sh urls

# Deploy de MFE (pasta dist inteira)
./localstack-helper.sh deploy <mfe-subdir> <local-path>

# Upload de arquivo específico
./localstack-helper.sh upload <mfe-subdir> <file-path>
```

## 📖 Exemplos de Uso

### 1. Deploy de Microfrontend Completo

```bash
# Build seu projeto
npm run build

# Deploy para LocalStack
./scripts/localstack-helper.sh deploy root ./dist

# Acessar
# http://localhost:4566/mfe-apps/root/index.html
```

### 2. Upload de Arquivo Individual

```bash
# Enviar um arquivo específico
./scripts/localstack-helper.sh upload shell ./index.html

# Enviar com path relativo
./scripts/localstack-helper.sh upload call-center ./dist/app.js
```

### 3. Usando AWS CLI Diretamente

Se preferir usar AWS CLI diretamente (requer credenciais):

```bash
# Listar buckets
awslocal s3 ls

# Sync pasta inteira (mais eficiente)
awslocal s3 sync ./dist s3://mfe-apps/root --delete

# Copy arquivo
awslocal s3 cp ./index.html s3://mfe-apps/root/

# Upload com metadata
awslocal s3 cp ./app.js s3://mfe-apps/shell/app.js \
  --cache-control "max-age=3600"

# Listar conteúdo bucket
awslocal s3 ls s3://mfe-apps/root/
```

## 🔍 Verificação de Saúde

```bash
# Status geral (recomendado)
./scripts/localstack-helper.sh status

# Ou direto (sem dependências)
curl http://localhost:4566/_localstack/health

# Com pretty-print JSON
curl -s http://localhost:4566/_localstack/health | jq
```

## 📊 Monitoramento

```bash
# Ver logs do LocalStack
cd compose/localstack
docker-compose logs -f

# Ver logs de erro
docker-compose logs localstack | grep -i error

# Ver detalhes de um comando específico
docker-compose logs localstack | grep "s3"
```

## 🔧 Customização

### Modificar localstack-helper.sh

Edite para adicionar novos comandos ou funções:

```bash
# Exemplo: Novo comando "clear-bucket"
clear_bucket() {
    awslocal s3 rm s3://$1 --recursive
}

# Adicione ao switch de comandos:
case "$1" in
    ...
    clear-bucket)
        clear_bucket "$2"
        ;;
esac
```

### Portas Padrão

Se mudar portas no docker-compose.yml, atualize:

```bash
LOCALSTACK_ENDPOINT="http://localhost:4566"  # Mudou?
```

## 🐛 Troubleshooting

### "Command not found: awslocal"

```bash
# Instale novamente
pip install awscli-local

# Ou use aws CLI standard
aws --endpoint-url http://localhost:4566 s3 ls
```

### "Connection refused"

LocalStack não está rodando:
```bash
cd compose/localstack
docker-compose up -d
sleep 30  # Aguarde inicialização
./../../scripts/localstack-helper.sh status
```

### "Permission denied"

Script sem permissão de execução:
```bash
chmod +x localstack-helper.sh
```

### "Bucket not found"

Verifique se bucket existe:
```bash
./localstack-helper.sh buckets

# Se não aparecer, crie:
awslocal s3 mb s3://novo-bucket
```

## 🚀 Exemplo Completo de Deployment

```bash
#!/bin/bash

# 1. Build aplicação
npm run build

# 2. Verificar status LocalStack
./scripts/localstack-helper.sh status || exit 1

# 3. Deploy para múltiplos MFEs
./scripts/localstack-helper.sh deploy root ./dist
./scripts/localstack-helper.sh deploy shell ./dist

# 4. Verificar URLs
./scripts/localstack-helper.sh urls

echo "✓ Deploy concluído!"
```

Salve como `deploy.sh` e deixe executável:
```bash
chmod +x deploy.sh
./deploy.sh
```

## 📝 Integração CI/CD

### GitHub Actions Exemplo

```yaml
name: Deploy to LocalStack

on: [push]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Build MFE
        run: npm run build
      
      - name: Start LocalStack
        run: |
          cd compose/localstack
          docker-compose up -d
          sleep 30
      
      - name: Deploy
        run: |
          pip install awscli-local
          cd repo-root
          ./scripts/localstack-helper.sh deploy root ./dist
```

## 📚 Referências

- [awscli-local GitHub](https://github.com/localstack/awscli-local)
- [LocalStack Documentation](https://docs.localstack.cloud/)
- [AWS S3 CLI Reference](https://docs.aws.amazon.com/cli/latest/reference/s3/)
- [AWS CLI Configuration](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html)

## 💡 Dicas

- Use `awslocal` para operações simples, é mais direto
- Para scripts automation, prefira `awslocal` com stdin/stdout
- Combine `awslocal` com `jq` para parsing JSON
- Teste localmente antes de aplicar em produção

---

**Última atualização**: Março 2026
