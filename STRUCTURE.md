# 📐 Estrutura do Projeto

Documentação sobre a organização do projeto e princípios de manutenção.

## 🎯 Princípios de Organização

### 1. **Separação por Responsabilidade**

Cada serviço/componente fica em seu próprio diretório:

```
compose/
├── kafka/          # Confluent Kafka ecosystem
├── databases/      # Relational, Cache, NoSQL
└── localstack/     # AWS emulation
```

**Benefício**: Fácil localizar código de um serviço específico

### 2. **Documentação Próxima ao Código**

Cada diretório tem seu próprio README.md:

```
compose/kafka/
├── docker-compose.yml
└── README.md      # Documentação específica
```

**Benefício**: Contexto imediato sem procurar em diversos arquivos

### 3. **Configuração Centralizada**

Variáveis de ambiente e settings em `.env` ou `config.sh`:

```
compose/localstack/
├── docker-compose.yml
├── init/
│   ├── config.sh              # Variáveis centralizadas
│   └── 01-setup-infrastructure.sh
```

**Benefício**: Mudar configurações em um único lugar

### 4. **Scripts Reutilizáveis**

Helpers e utilitários em `scripts/`:

```
scripts/
├── localstack-helper.sh   # Gerenciar LocalStack
└── README.md              # Como usar
```

**Benefício**: Não duplicar lógica, fácil encontrar ferramentas

## 📂 Estrutura Completa Explicada

```
infraestrutura/
│
├── 📚 docs/                        # Documentação centralizada
│   ├── README.md                   # Visão geral dos serviços
│   ├── QUICKSTART.md               # Início rápido (5 min)
│   ├── INDEX.md                    # Índice de documentação
│   └── [SETUP.md]                  # (Opcional) Configuração avançada
│
├── 🐳 compose/                     # Docker Compose configurations
│   │
│   ├── kafka/                      # Confluent Kafka Suite
│   │   ├── docker-compose.yml      # Container definitions
│   │   └── README.md               # Especificidades Kafka
│   │
│   ├── databases/                  # MySQL, Redis, MongoDB
│   │   ├── docker-compose.yml
│   │   └── README.md
│   │
│   └── localstack/                 # AWS Local (S3, CloudFront, Route53)
│       ├── docker-compose.yml
│       ├── README.md
│       ├── localstack-data/        # (Ignored) Dados persistidos
│       └── init/                   # Scripts de inicialização
│           ├── 01-setup-infrastructure.sh
│           ├── config.sh
│           └── README.md
│
├── 🛠️ scripts/                     # Utilitários e helpers
│   ├── localstack-helper.sh        # Gerenciar recursos LocalStack
│   └── README.md                   # Como usar scripts
│
├── ⚙️ Arquivo de Configuração
│   ├── .gitignore                  # Git ignores
│   ├── Makefile                    # Atalhos de comando
│   ├── .env                        # (Not in repo) Variáveis sensiveis
│   └── docker-compose.yml          # (Opcional) Master orchestrator
│
└── 📖 Este arquivo
    ├── README.md                   # Documentação (você está aqui!)
    ├── STRUCTURE.md                # Explicação da organização
    └── outros...
```

## 🏗️ Padrões Adopted

### Docker Compose

Cada serviço tem seu próprio `docker-compose.yml`:

```yaml
# compose/kafka/docker-compose.yml
version: "3.8"
services:
  zookeeper:
    image: ...
    networks:
      - infraestrutura
  kafka-broker:
    image: ...
    depends_on:
      - zookeeper
    networks:
      - infraestrutura

networks:
  infraestrutura:
    driver: bridge
```

**Estratégia**: 
- ✅ Cada serviço é independente
- ✅ Redes nomeadas para inter-container communication
- ✅ Volumes persistidos quando necessário

### Naming Convention

```
Services:      kafka-broker (hyphenated, lowercase)
Networks:      infraestrutura (consistent across services)
Volumes:       kafka-data, mysql-data (descriptive)
Env Vars:      KAFKA_BROKER_ID (UPPERCASE_UNDERSCORE)
```

### Environment Variables

Padrão de organizações:

```bash
# Primeiro: Service config
KAFKA_BROKER_ID=1
KAFKA_ZOOKEEPER_CONNECT=zookeeper:2181

# Segundo: Application config
KAFKA_AUTO_CREATE_TOPICS_ENABLE=true
KAFKA_DELETE_TOPIC_ENABLE=true

# Terceiro: Performance (se aplicável)
KAFKA_JVM_PERFORMANCE_OPTS="-Xmx2G -Xms2G"
```

## 🔄 Fluxos Comuns

### Modelo S3 de Microfrontends (Infra)

No LocalStack, a infraestrutura de MFEs utiliza **bucket único com subdiretórios**:

```text
s3://mfe-apps/
├── root/
├── shell/
├── call-center/
└── call-center-legacy/
```

Isso simplifica permissões, deploy e observabilidade, mantendo isolamento lógico por prefixo.

### Adicionar Novo Serviço AWS no LocalStack

1. **Editar `compose/localstack/init/config.sh`**
   ```bash
   # Adicionar variáveis
   NEW_SERVICE_PARAM="value"
   ```

2. **Editar `compose/localstack/init/01-setup-infrastructure.sh`**
   ```bash
   # Adicionar função
   setup_new_service() {
       echo "Setting up new service..."
       awslocal ...
   }
   
   # Chamar função
   setup_new_service
   ```

3. **Atualizar `compose/localstack/README.md`**
   - Documentar novo recurso
   - Adicionar exemplos de uso

### Adicionar Novo Banco de Dados

1. **Editar `compose/databases/docker-compose.yml`**
   - Adicionar novo service
   - Configurar volumes
   - Definir healthcheck

2. **Atualizar documentation** - `compose/databases/README.md`

3. **Testar**
   ```bash
   cd compose/databases
   docker-compose up -d
   docker-compose ps
   ```

### Criar Novo Script Helper

1. **Criar arquivo em `scripts/`**
   ```bash
   #!/bin/bash
   # scripts/my-helper.sh
   
   source ./scripts/common.sh  # (se existir)
   
   main() {
       # Sua lógica
   }
   
   main "$@"
   ```

2. **Tornar executável**
   ```bash
   chmod +x scripts/my-helper.sh
   ```

3. **Documentar em `scripts/README.md`**

## 📊 Decisões Arquiteturais

### Por que não um único docker-compose.yml?

❌ Um único arquivo gigante:
- Difícil de entender
- Mudança em um serviço afeta todos
- Duro carregar 20+ contêineres se precisa apenas 2

✅ Múltiplos arquivos:
- Cada serviço é autossuficiente
- Inicie seletivamente
- Mais fácil de manter
- Possibilita CI/CD isolado

### Por que diretório `init/` para scripts LocalStack?

❌ Scripts soltos:
- Difícil manter ordem
- Não está claro quando executam
- Sem padronização

✅ Diretório `init/`:
- LocalStack executa automaticamente
- Padrão conhecido (/.../ready.d/)
- Fácil adicionar novos scripts (01-, 02-, etc)

## 🎓 Best Practices

### 1. Manutenção de Documentação

- Quando mudar código, atualize README correspondente
- Use exemplos reais no README
- Incluir troubleshooting common

### 2. Versionamento

```bash
# Tag releases
git tag v1.0.0-kafka
git tag v1.1.0-localstack

# Ou use SemVer para todo projeto
git tag v2.0.0  # Major.Minor.Patch
```

### 3. Teste de Mudanças

```bash
# Antes de commitar
make clean
make all
make status

# Testar um serviço específico
cd compose/kafka
docker-compose up -d
docker-compose logs
docker-compose down
```

### 4. Backup de Dados

```bash
# Antes de operações destrutivas
docker-compose exec mysql mysqldump -u root -ppassword > backup.sql
docker-compose exec mongodb mongodump -o /tmp/backup

# Ou
docker-compose exec localstack tar -czf /tmp/localstack-backup.tar.gz /tmp/localstack/data
```

## 🚀 Melhorias Futuras

Possíveis extensions:

- [] **docker-compose.yml master** em raiz para orquestração
- [] **Terraform/Helm** para produção
- [] **Monitoramento centralizado** (Prometheus, Grafana)
- [] **Logging centralizado** (ELK stack)
- [] **Template CI/CD** para GitHub Actions, GitLab CI, etc
- [] **Health checks dashboard**
- [] **Backup automatizado**

## 📝 Convenções de Naming

| Item | Padrão | Exemplo |
|------|--------|---------|
| Directory | kebab-case | `compose/localstack/init/` |
| Docker name | kebab-case | `kafka-broker` |
| Variables | UPPER_SNAKE_CASE | `KAFKA_BROKER_ID` |
| Functions | snake_case | `setup_infrastructure()` |
| Files | kebab-case | `01-setup-infrastructure.sh` |

## 🔒 Segurança

⚠️ **Padrão para DESENVOLVIMENTO apenas**:

- Credenciais hardcoded em docker-compose
- Redes abertas localmente
- Sem autenticação em alguns serviços

✅ **Para PRODUÇÃO**:

- Use `.env` e não commite
- Restrict network access
- Implemente autenticação forte
- Use secrets management (Vault, AWS Secrets Manager)
- Habilite SSL/TLS

## 🤝 Contribuição

Ao adicionar novos serviços/features:

1. Siga structure patterns estabelecidos
2. Adicione README descritivo
3. Atualize documentação principal
4. Teste localmente antes de PR
5. Mantenha compatibilidade com serviços existentes

---

**Última atualização**: Março 2026

Perguntas? Veja [INDEX.md](docs/INDEX.md) para links de documentação.
