# 🚀 COMEÇAR AGORA


## 1️⃣ Leia a Visão Geral (1 min)

```bash
cat README.md
```

## 2️⃣ Siga o Quickstart (2 min)

```bash
cat docs/QUICKSTART.md
```

## 3️⃣ Escolha Sua Próxima Ação

### 🎯 Sou Novo Usuário
```bash
# Ler índice de documentação completo
cat docs/INDEX.md
```

### 🔧 Quero Iniciar Serviços
```bash
# Ver comandos disponíveis
make help

# Iniciar todos os serviços
make all

# Ou iniciar seletivamente
make kafka        # apenas Kafka
make databases    # apenas Databases
make localstack   # apenas LocalStack
```

### 📚 Quero Entender a Estrutura  
```bash
# Explicação completa da nova organização
cat STRUCTURE.md

# Ou migração da estrutura anterior
cat MIGRATION.md
```

### 📖 Quero Aprender um Serviço
```bash
# Kafka
cat compose/kafka/README.md

# Databases (MySQL, Redis, MongoDB)
cat compose/databases/README.md

# LocalStack (AWS local)
cat compose/localstack/README.md

# Scripts helpers
cat scripts/README.md
```

### ⚙️ Quero Usar Scripts
```bash
# Ver local dos scripts
cd scripts && cat README.md

# Usar LocalStack helper
./scripts/localstack-helper.sh status
./scripts/localstack-helper.sh buckets
```

### 🔍 Estou em Problemas
```bash
# Ver logs de um serviço
make logs SRC=kafka        # Kafka logs
make logs SRC=localstack   # LocalStack logs
make logs SRC=databases    # Database logs

# Ver status de todos
make status

# Ver documentação de troubleshooting
cat docs/README.md         # Seção FAQ
```

---

## 📋 Resumo da Nova Estrutura

```
📍 Documentação
   └─ docs/ (INDEX.md, README.md, QUICKSTART.md)

📍 Componentes
   ├─ compose/kafka/         (Confluent Kafka)
   ├─ compose/databases/     (MySQL, Redis, MongoDB)
   └─ compose/localstack/    (AWS local para MFEs)

📍 Ferramentas
   └─ scripts/               (localstack-helper.sh, etc)

📍 Auxiliares
   ├─ README.md              (visão geral)
   ├─ STRUCTURE.md           (arquitetura)
   ├─ MIGRATION.md           (migração)
   ├─ Makefile               (atalhos)
   └─ .gitignore             (ignores)
```


## 🎯 Próximos Passos

```bash
# 1. Explorar a documentação
cat docs/README.md

# 2. Escolher um serviço para começar
cd compose/kafka      # ou databases, ou localstack
cat README.md

# 3. Iniciar
docker-compose up -d

# 4. Verificar
docker-compose ps

# 5. Ver logs
docker-compose logs -f
```

## 💡 Dicas Rápidas

```bash
# Iniciar todos
make all

# Ver status
make status

# Parar tudo
make stop

# Ver logs de um serviço
make logs SRC=localstack

# Limpar dados (cuidado!)
make clean-all
```

---

**Pronto para começar! 🎉**

Qualquer dúvida, consulte `docs/INDEX.md` para navegação completa.
