# ☁️ LocalStack - AWS Local

Infraestrutura AWS local para desenvolvimento e teste sem custos, ideal para microfrontends.

## 🎯 Serviços Incluídos

### AWS Services Emulados

| Serviço | Porta | Descrição |
|---------|-------|-----------|
| **S3** | 4566 | Armazenamento de objetos (buckets para MFEs) |
| **CloudFront** | 4566 | CDN e distribuição de conteúdo |
| **Route53** | 4566 | DNS e gerenciamento de domínios |

## 📁 Estrutura S3 (Bucket Único)

Bucket criado automaticamente:

```
mfe-apps/
├── root/                 # Microfrontend Root
├── shell/                # Microfrontend Shell
├── call-center/          # Microfrontend Call Center
└── call-center-legacy/   # Microfrontend Call Center Legacy
```

O bucket possui:
- ✅ CORS habilitado
- ✅ Website hosting configurado
- ✅ Políticas públicas de leitura (desenvolvimento)
- ✅ Compressão e cache otimizados

## 🚀 Início Rápido

### 1. Iniciar LocalStack

```bash
cd compose/localstack
docker-compose up -d
```

Aguarde ~30 segundos para inicialização completa.

### 2. Verificar Status

```bash
../../scripts/localstack-helper.sh status
```

Ou diretamente:
```bash
curl http://localhost:4566/_localstack/health
```

## 🔧 Usar LocalStack Helper

O script `localstack-helper.sh` oferece vários comandos úteis:

### Visualizar Recursos

```bash
# Listar buckets S3
./scripts/localstack-helper.sh buckets

# Listar conteúdo de um MFE no bucket único
./scripts/localstack-helper.sh list root

# Listar distribuições CloudFront
./scripts/localstack-helper.sh distributions

# Listar registros DNS
./scripts/localstack-helper.sh dns

# Ver todas as URLs
./scripts/localstack-helper.sh urls
```

### Deploy de Microfrontends

#### Opção 1: Deploy de pasta inteira (Recomendado)
```bash
./scripts/localstack-helper.sh deploy root ./mfe-root/dist
./scripts/localstack-helper.sh deploy shell ./mfe-shell/dist
```

#### Opção 2: Upload de arquivo específico
```bash
./scripts/localstack-helper.sh upload root ./index.html
./scripts/localstack-helper.sh upload root ./script.js
```

#### Opção 3: Usar awslocal diretamente
```bash
awslocal s3 sync ./dist s3://mfe-apps/root --delete
awslocal s3 cp ./index.html s3://mfe-apps/root/
```

## 🌐 Acessar Aplicações

### URLs Públicas

```bash
# LocalStack Gateway
http://localhost:4566

# S3 Virtual Hosted-Style
http://localhost:4566/mfe-apps/root/
http://localhost:4566/mfe-apps/shell/

# CloudFront (après configurar)
http://d123abc.cloudfront.localhost.localstack.cloud/
```

## 🔌 Configuração de Cliente AWS

### Using awslocal CLI

```bash
# Instalar (se necessário)
pip install awscli-local

# Usar awslocal (substitui aws)
awslocal s3 ls
awslocal s3 cp file.txt s3://bucket/
```

### Using AWS CLI com endpoint

```bash
# Listar buckets
aws s3 --endpoint-url http://localhost:4566 ls

# Criar bucket
aws s3 --endpoint-url http://localhost:4566 mb s3://new-bucket

# Upload arquivo
aws s3 --endpoint-url http://localhost:4566 cp ./file.txt s3://bucket/
```

### SDK Programático (Node.js exemplo)

```javascript
const AWS = require('aws-sdk');

const s3 = new AWS.S3({
  endpoint: 'http://localhost:4566',
  s3ForcePathStyle: true,
  accessKeyId: 'test',
  secretAccessKey: 'test',
  region: 'us-east-1',
});

// Listar buckets
s3.listBuckets((err, data) => {
  console.log(data.Buckets);
});

// Upload
s3.putObject({
  Bucket: 'mfe-apps',
  Key: 'root/file.js',
  Body: Buffer.from('console.log("test");'),
}, (err) => {
  if (!err) console.log('Upload successful');
});
```

## 📊 Casos de Uso Comuns

### 1. Deploy de Build Estático

```bash
# Build seu MFE
npm run build

# Deploy para LocalStack
./scripts/localstack-helper.sh deploy root ./dist

# Acessar via browser
# http://localhost:4566/mfe-apps/root/index.html
```

### 2. Sincronizar Múltiplos Arquivos

```bash
awslocal s3 sync ./dist s3://mfe-apps/root \
  --exclude "*.map" \
  --delete
```

### 3. Testar CORS

```bash
# Verificar CORS de um bucket
awslocal s3api get-bucket-cors --bucket mfe-apps
```

### 4. Configurar Cache Headers

```bash
awslocal s3api put-object-acl \
  --bucket mfe-apps \
  --key root/index.html \
  --acl public-read
```

## 🔑 Credenciais

LocalStack em desenvolvimento aceita qualquer credencial:

```
Access Key: test
Secret Key: test
Region: us-east-1
Endpoint: http://localhost:4566
```

## 💾 Persistência de Dados

Os dados do LocalStack são salvos em:
```
compose/localstack/localstack-data/
```

Para limpar todos os dados:
```bash
docker-compose down -v
rm -rf localstack-data/
docker-compose up -d
```

## 🔧 Scripts de Inicialização

Scripts automáticos em `init/`:

- `01-setup-infrastructure.sh` - Cria buckets, distribuições CloudFront, registros DNS
- `config.sh` - Configurações centralizadas

Edite base files para customizar criação automática de recursos.

## 📊 Debugging

### Verificar Logs

```bash
docker-compose logs -f localstack
```

### Listar Todos os Recursos

```bash
# Buckets S3
awslocal s3 ls

# Distribuições
awslocal cloudfront list-distributions

# Registros DNS
awslocal route53 list-hosted-zones
```

### Health Check

```bash
# Status geral
curl -s http://localhost:4566/_localstack/health | jq

# Verificar serviços específicos
curl http://localhost:4566/_localstack/health/ready
```

## 🛑 Parar e Limpar

```bash
# Parar containers
docker-compose down

# Remover dados persistentes
docker-compose down -v
rm -rf localstack-data/

# Remover tudo (imagens, containers, volumes, networks)
docker-compose down -v --rmi all
```

## 📖 Referências

- [LocalStack Documentation](https://docs.localstack.cloud)
- [AWS S3 API](https://docs.aws.amazon.com/s3/latest/API/)
- [AWS CloudFront API](https://docs.aws.amazon.com/cloudfront/latest/APIReference/)
- [AWS Route53 API](https://docs.aws.amazon.com/route53/latest/APIReference/)

---

**Última atualização**: Março 2026
