# 🚀 Guia Rápido - Infraestrutura LocalStack para Microfrontends

## Início Rápido

### 1. Iniciar o LocalStack

```bash
docker-compose -f compose/localstack/docker-compose.yml up -d
```

Aguarde cerca de 30 segundos para a inicialização completa. A infraestrutura será criada automaticamente.

### 2. Verificar Status

```bash
./scripts/localstack-helper.sh status
```

Ou diretamente:

```bash
curl http://localhost:4566/_localstack/health
```

### 3. Ver Recursos Criados

```bash
# Ver todos os buckets S3
./scripts/localstack-helper.sh buckets

# Ver distribuições CloudFront
./scripts/localstack-helper.sh distributions

# Ver registros DNS
./scripts/localstack-helper.sh dns

# Ver todas as URLs
./scripts/localstack-helper.sh urls
```

## Deploy de um Microfrontend

### Opção 1: Usando o Helper Script (Recomendado)

```bash
# Deploy de uma pasta dist inteira
./scripts/localstack-helper.sh deploy root ./mfe-root/dist

# Upload de um arquivo específico
./scripts/localstack-helper.sh upload root ./index.html

# Listar o que foi deployado
./scripts/localstack-helper.sh list root
```

### Opção 2: Usando AWS CLI Local

```bash
# Instalar awscli-local (se ainda não tiver)
pip install awscli-local

# Fazer sync de uma pasta para subdiretório do bucket único
awslocal s3 sync ./mfe-root/dist/ s3://mfe-apps/root/ --delete

# Upload de arquivo único
awslocal s3 cp ./index.html s3://mfe-apps/root/

# Listar conteúdo
awslocal s3 ls s3://mfe-apps/root/ --recursive
```

## Acessar os Microfrontends

### Via Buckets S3 (Acesso Direto)

```bash
# Abrir no navegador ou usar curl
curl http://localhost:4566/mfe-apps/root/index.html
curl http://localhost:4566/mfe-apps/shell/
curl http://localhost:4566/mfe-apps/call-center/
```

### URLs Disponíveis

- MFE Root: http://localhost:4566/mfe-apps/root/
- MFE Shell: http://localhost:4566/mfe-apps/shell/
- MFE Call Center: http://localhost:4566/mfe-apps/call-center/
- MFE Call Center Legacy: http://localhost:4566/mfe-apps/call-center-legacy/

## Estrutura dos Microfrontends (bucket único)

```
s3://mfe-apps/root/                  # Microfrontend Root
s3://mfe-apps/shell/                 # Microfrontend Shell (container)
s3://mfe-apps/call-center/           # Microfrontend Call Center
s3://mfe-apps/call-center-legacy/    # Microfrontend Call Center Legacy
```

## Comandos Úteis

### Helper Script

```bash
# Ver ajuda completa
./scripts/localstack-helper.sh help

# Health check detalhado
./scripts/localstack-helper.sh health

# Ver todas as URLs
./scripts/localstack-helper.sh urls
```

### AWS CLI Local

```bash
# Listar buckets
awslocal s3 ls

# Baixar arquivo do S3
awslocal s3 cp s3://mfe-apps/shell/index.html ./downloaded.html

# Deletar arquivo
awslocal s3 rm s3://mfe-apps/shell/old-file.js

# Sync (download)
awslocal s3 sync s3://mfe-apps/shell/ ./local-backup/

# CloudFront - Listar distribuições
awslocal cloudfront list-distributions

# CloudFront - Invalidar cache
awslocal cloudfront create-invalidation \
  --distribution-id <DIST_ID> \
  --paths "/*"

# Route53 - Listar zonas
awslocal route53 list-hosted-zones

# Route53 - Listar registros
awslocal route53 list-resource-record-sets --hosted-zone-id <ZONE_ID>
```

## Workflow de Desenvolvimento

### 1. Desenvolver Localmente

```bash
cd mfe-root
npm install
npm run dev  # Desenvolvimento local normal
```

### 2. Build para Produção (LocalStack)

```bash
npm run build
```

### 3. Deploy para LocalStack

```bash
cd ..  # Voltar para raiz
./scripts/localstack-helper.sh deploy root ./mfe-root/dist
```

### 4. Testar

```bash
curl http://localhost:4566/mfe-apps/root/
# Ou abrir no navegador
```

### 5. Iterar

Repita os passos 2-4 conforme necessário.

## Exemplo de Projeto React

```javascript
// src/config.js
const config = {
  // Para LocalStack
  s3Endpoint: 'http://localhost:4566',
  
  // URLs dos outros microfrontends
  rootUrl: 'http://localhost:4566/mfe-apps/root/',
  shellUrl: 'http://localhost:4566/mfe-apps/shell/',
  callCenterUrl: 'http://localhost:4566/mfe-apps/call-center/',
  callCenterLegacyUrl: 'http://localhost:4566/mfe-apps/call-center-legacy/',
};

export default config;
```

## Integração com Module Federation (Webpack 5)

```javascript
// webpack.config.js
const ModuleFederationPlugin = require('webpack/lib/container/ModuleFederationPlugin');

module.exports = {
  plugins: [
    new ModuleFederationPlugin({
      name: 'root',
      remotes: {
        shell: 'shell@http://localhost:4566/mfe-apps/shell/remoteEntry.js',
        callCenter: 'callCenter@http://localhost:4566/mfe-apps/call-center/remoteEntry.js',
        callCenterLegacy: 'callCenterLegacy@http://localhost:4566/mfe-apps/call-center-legacy/remoteEntry.js',
      },
      shared: {
        react: { singleton: true },
        'react-dom': { singleton: true },
      },
    }),
  ],
};
```

## Troubleshooting

### LocalStack não está iniciando

```bash
# Ver logs
docker-compose -f compose/localstack/docker-compose.yml logs -f

# Reiniciar
docker-compose -f compose/localstack/docker-compose.yml restart

# Parar e remover volumes
docker-compose -f compose/localstack/docker-compose.yml down -v
docker-compose -f compose/localstack/docker-compose.yml up -d
```

### Bucket não existe

```bash
# Listar buckets disponíveis
awslocal s3 ls

# Se necessário, criar bucket principal manualmente
awslocal s3 mb s3://mfe-apps
```

### CORS errors

Os buckets já estão configurados com CORS permissivo. Se ainda assim houver problemas:

```bash
awslocal s3api put-bucket-cors --bucket mfe-apps --cors-configuration '{
  "CORSRules": [{
    "AllowedHeaders": ["*"],
    "AllowedMethods": ["GET", "HEAD", "PUT", "POST"],
    "AllowedOrigins": ["*"],
    "ExposeHeaders": ["ETag"]
  }]
}'
```

### Cache do navegador

Limpe o cache do navegador ou use DevTools em modo "Disable cache".

## Parar o LocalStack

```bash
# Parar (mantém dados)
docker-compose -f compose/localstack/docker-compose.yml down

# Parar e remover dados
docker-compose -f compose/localstack/docker-compose.yml down -v
```

## Próximos Passos

1. Configurar CI/CD para deploy automático
2. Adicionar autenticação (Cognito via LocalStack)
3. Configurar Lambda@Edge para roteamento customizado
4. Adicionar monitoring e logs
5. Implementar versionamento de microfrontends

## Recursos Adicionais

- [LocalStack Docs](https://docs.localstack.cloud/)
- [Module Federation](https://webpack.js.org/concepts/module-federation/)
- [Micro-Frontends](https://micro-frontends.org/)
- [AWS S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
