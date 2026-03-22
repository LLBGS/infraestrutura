# Infraestrutura - Ambiente Completo de Desenvolvimento

Ambiente completo com:
- **Confluent Kafka** - Streaming de dados
- **Databases** - MySQL 8, Redis, MongoDB
- **LocalStack** - Infraestrutura AWS local (S3, CloudFront, Route53) para microfrontends

## 📦 Serviços Incluídos

### Kafka Suite (suit-confluent-kafka.yml)
- **Zookeeper** - 172.25.0.11:2181
- **Kafka Broker** - 172.25.0.12:9092
- **Schema Registry** - 172.25.0.13:8081
- **Kafka Connect** - 172.25.0.14:8083
- **Control Center** - 172.25.0.6:9021
- **ksqlDB Server** - 172.25.0.7:8088
- **ksqlDB CLI** - 172.25.0.8
- **ksql-datagen** - 172.25.0.9
- **REST Proxy** - 172.25.0.10:8082

### Databases (suit-databases.yml)
- **MySQL 8** - 172.25.0.20:3306
  - User: `user`
  - Password: `local-dev-mysql-user-pass-change-me`
  - Database: `myapp`
  
- **Redis** - 172.25.0.21:6379

- **MongoDB** - 172.25.0.22:27017
  - User: `root`
  - Password: `local-dev-mongo-root-pass-change-me`
  
- **Mongo Express** (UI) - 172.25.0.23:8084
  - User: `admin`
  - Password: `local-dev-mongo-express-pass-change-me`

- **Node.js App** - 172.25.0.30:3000

### LocalStack (suit-localstack.yml)
Infraestrutura AWS local para microfrontends:
- **LocalStack** - localhost:4566
  - Serviços: S3, CloudFront, Route53
  - Persistência habilitada
  - Health Check: http://localhost:4566/_localstack/health

**Recursos criados automaticamente:**

**S3 Buckets:**
- `mfe-root` - Microfrontend Root
- `mfe-shell` - Microfrontend Shell
- `mfe-call-center` - Microfrontend Call Center
- `mfe-call-center-legacy` - Microfrontend Call Center Legacy

**CloudFront Distributions:**
- Uma distribuição para cada bucket S3
- Cache configurado (TTL customizável)
- Compressão habilitada
- Tratamento de erros 404

**Route53:**
- Zona hospedada: `microfrontend.local`
- Registros DNS:
  - `root.microfrontend.local` → mfe-root
  - `shell.microfrontend.local` → mfe-shell
  - `call-center.microfrontend.local` → mfe-call-center
  - `call-center-legacy.microfrontend.local` → mfe-call-center-legacy

## 🚀 Como Usar

### 1. Iniciar o Kafka primeiro (cria a rede)

```bash
docker-compose -f suit-confluent-kafka.yml up -d
```

### 2. Iniciar os bancos de dados

```bash
docker-compose -f suit-databases.yml up -d
```

### 3. Iniciar o LocalStack (infraestrutura AWS)

```bash
docker-compose -f suit-localstack.yml up -d
```

A inicialização criará automaticamente:
- Buckets S3 para cada microfrontend
- Distribuições CloudFront
- Zona Route53 e registros DNS

Para ver os logs de inicialização:
```bash
docker-compose -f suit-localstack.yml logs -f
```

### 4. Verificar status dos containers

```bash
docker ps
```

### 4. Ver logs

```bash
# Kafka
docker-compose -f suit-confluent-kafka.yml logs -f broker

# Databases
docker-compose -f databases.yml logs -f mysql redis mongodb

# Node.js App
docker-compose -f databases.yml logs -f nodejs-app
```

## 🔍 Acessar serviços

- **Kafka Control Center**: http://localhost:9021
- **Mongo Express**: http://localhost:8084
- **Node.js API**: http://localhost:3000/health
- **Schema Registry**: http://localhost:8081
- **REST Proxy**: http://localhost:8082
- **LocalStack Health**: http://localhost:4566/_localstack/health
- **LocalStack S3**: http://localhost:4566/mfe-shell/ (exemplo)

### Acessar LocalStack via AWS CLI

Instale o `awslocal` (wrapper do AWS CLI para LocalStack):

```bash
pip install awscli-local
```

Exemplos de uso:

```bash
# Listar buckets S3
awslocal s3 ls

# Listar arquivos em um bucket
awslocal s3 ls s3://mfe-shell/

# Fazer upload de um arquivo
awslocal s3 cp ./dist/index.html s3://mfe-shell/

# Fazer upload de uma pasta inteira
awslocal s3 sync ./dist/ s3://mfe-shell/ --delete

# Listar distribuições CloudFront
awslocal cloudfront list-distributions

# Listar zonas Route53
awslocal route53 list-hosted-zones

# Listar registros DNS
awslocal route53 list-resource-record-sets --hosted-zone-id <ZONE_ID>
```

## 🧪 Testar a aplicação Node.js

### Health Check
```bash
curl http://localhost:3000/health
```

### Teste MySQL
```bash
curl http://localhost:3000/mysql/test
```

### Teste Redis
```bash
# Salvar valor
curl -X POST http://localhost:3000/redis/set \
  -H "Content-Type: application/json" \
  -d '{"key":"nome","value":"João"}'

# Buscar valor
curl http://localhost:3000/redis/get/nome
```

### Teste MongoDB
```bash
# Inserir documento
curl -X POST http://localhost:3000/mongodb/insert \
  -H "Content-Type: application/json" \
  -d '{"nome":"Maria","idade":25,"cidade":"São Paulo"}'

# Buscar documentos
curl http://localhost:3000/mongodb/find
```

### Teste Kafka
```bash
curl -X POST http://localhost:3000/kafka/produce \
  -H "Content-Type: application/json" \
  -d '{"topic":"test-topic","message":{"evento":"teste","data":"2026-03-04"}}'
```

### Teste LocalStack (S3)
```bash
# Criar um arquivo de teste
echo "<h1>Hello Microfrontend</h1>" > index.html

# Fazer upload para S3
awslocal s3 cp index.html s3://mfe-root/

# Acessar via URL
curl http://localhost:4566/mfe-root/index.html

# Listar objetos no bucket
awslocal s3 ls s3://mfe-root/

# Verificar health do LocalStack
curl http://localhost:4566/_localstack/health
```

## 🛑 Parar os serviços

```bash
# Parar LocalStack
docker-compose -f suit-localstack.yml down

# Parar databases
docker-compose -f suit-databases.yml down

# Parar Kafka
docker-compose -f suit-confluent-kafka.yml down

# Parar e remover volumes (apaga dados)
docker-compose -f suit-databases.yml down -v
docker-compose -f suit-confluent-kafka.yml down -v
docker-compose -f suit-localstack.yml down -v
```

## 🌐 Rede

Todos os serviços estão na rede bridge `kafka_network` com subnet `172.25.0.0/16` e gateway `172.25.0.1`.

Os serviços podem se comunicar entre si usando seus hostnames:
- `mysql:3306`
- `redis:6379`
- `mongodb:27017`
- `broker:29092` (comunicação interna do Kafka)
- `localhost:9092` (comunicação externa do Kafka)

## 📝 Conectar de aplicações externas

### MySQL
```javascript
const mysql = require('mysql2/promise');
const connection = await mysql.createConnection({
  host: 'localhost', // ou 172.25.0.20
  port: 3306,
  user: 'user',
  password: 'local-dev-mysql-user-pass-change-me',
  database: 'myapp'
});
```

### Redis
```javascript
const redis = require('redis');
const client = redis.createClient({
  socket: {
    host: 'localhost', // ou 172.25.0.21
    port: 6379
  }
});
```

### MongoDB
```javascript
const { MongoClient } = require('mongodb');
const client = new MongoClient('mongodb://root:local-dev-mongo-root-pass-change-me@localhost:27017/?authSource=admin');
```

### Kafka
```javascript
const { Kafka } = require('kafkajs');
const kafka = new Kafka({
  clientId: 'my-app',
  brokers: ['localhost:9092'] // ou 172.25.0.12:9092
});
```

### LocalStack (S3)
```javascript
const AWS = require('aws-sdk');

// Configurar AWS SDK para usar LocalStack
const s3 = new AWS.S3({
  endpoint: 'http://localhost:4566',
  accessKeyId: 'test',
  secretAccessKey: 'test',
  s3ForcePathStyle: true,
  region: 'us-east-1'
});

// Fazer upload
await s3.putObject({
  Bucket: 'mfe-root',
  Key: 'index.html',
  Body: '<h1>Hello</h1>',
  ContentType: 'text/html'
}).promise();

// Fazer download
const data = await s3.getObject({
  Bucket: 'mfe-root',
  Key: 'index.html'
}).promise();
```

### LocalStack (CloudFront)
```javascript
const cloudfront = new AWS.CloudFront({
  endpoint: 'http://localhost:4566',
  accessKeyId: 'test',
  secretAccessKey: 'test',
  region: 'us-east-1'
});

// Listar distribuições
const distributions = await cloudfront.listDistributions().promise();
```

### LocalStack (Route53)
```javascript
const route53 = new AWS.Route53({
  endpoint: 'http://localhost:4566',
  accessKeyId: 'test',
  secretAccessKey: 'test',
  region: 'us-east-1'
});

// Listar zonas hospedadas
const zones = await route53.listHostedZones().promise();
```

## ⚠️ Notas

- Os IPs usam a subnet 172.25.0.0/16 (para evitar conflito com a rede bridge padrão do Docker)
- Certifique-se de ter as portas disponíveis: 2181, 3000, 3306, 4510-4566, 6379, 8081-8084, 8088, 9021, 9092, 9101, 27017
- Mongo Express está na porta 8084 para evitar conflito com Schema Registry (8081) e REST Proxy (8082)
- Para produção, altere as senhas padrão
- **LocalStack**: Os dados são persistidos em `./localstack-data/` (não commitado no git)
- **LocalStack**: Credenciais AWS podem ser qualquer valor (ex: `test`/`test`) - são ignoradas localmente
- **LocalStack**: Scripts de inicialização estão em `./localstack-init/` e são executados automaticamente

## 📁 Estrutura do Projeto

```
.
├── suit-confluent-kafka.yml      # Kafka e componentes
├── suit-databases.yml            # MySQL, Redis, MongoDB, Node.js
├── suit-localstack.yml           # LocalStack (S3, CloudFront, Route53)
├── localstack-init/              # Scripts de inicialização do LocalStack
│   ├── 01-setup-infrastructure.sh
│   ├── config.sh
│   └── README.md
├── localstack-data/              # Dados persistidos (ignorado pelo git)
└── README.md
```

## 🏗️ Arquitetura de Microfrontend

A infraestrutura LocalStack foi configurada para suportar uma arquitetura de microfrontend com:

1. **MFE Root**: Aplicação raiz que gerencia os microfrontends
2. **MFE Shell**: Container/Shell principal que carrega os microfrontends
3. **MFE Call Center**: Microfrontend do Call Center (versão atual)
4. **MFE Call Center Legacy**: Microfrontend do Call Center (versão legada)
5. **CloudFront**: CDN para servir os microfrontends
6. **Route53**: Roteamento DNS para cada microfrontend

### Fluxo de Deploy

```bash
# 1. Build do microfrontend
cd mfe-root
npm run build

# 2. Deploy para S3
awslocal s3 sync ./dist/ s3://mfe-root/ --delete

# 3. Invalidar cache do CloudFront (opcional)
awslocal cloudfront create-invalidation \
  --distribution-id <DIST_ID> \
  --paths "/*"

# 4. Acessar
curl http://localhost:4566/mfe-root/
```
