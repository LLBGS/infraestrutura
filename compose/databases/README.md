# 🗄️ Database Suite

Conjunto de bancos de dados para desenvolvimento com armazenamento relacional, cache e NoSQL.

## 📋 Serviços Incluídos

| Banco | IP | Porta | User | Password | Database |
|-------|-----|-------|------|----------|----------|
| **MySQL 8** | 172.25.0.20 | 3306 | `user` | `local-dev-mysql-user-pass-change-me` | `myapp` |
| **Redis** | 172.25.0.21 | 6379 | - | - | - |
| **MongoDB** | 172.25.0.22 | 27017 | `root` | `local-dev-mongo-root-pass-change-me` | - |
| **Mongo Express** | 172.25.0.23 | 8084 | `admin` | `local-dev-mongo-express-pass-change-me` | - |

## 🚀 Início Rápido

### Iniciar todos os serviços

```bash
cd compose/databases
docker-compose up -d
```

### Verificar status

```bash
docker-compose ps
```

## 🔌 Conexão e Uso

### MySQL 8

#### Via CLI
```bash
docker-compose exec mysql mysql -u user -plocal-dev-mysql-user-pass-change-me myapp
```

#### Com cliente externo (MySQL Workbench, DBeaver, etc)
```
Host: localhost
Port: 3306
User: user
Password: local-dev-mysql-user-pass-change-me
Database: myapp
```

#### Criar nova database
```bash
docker-compose exec mysql mysql -u root -proot \
  -e "CREATE DATABASE novo_db;"
```

### Redis

#### Conectar via CLI
```bash
docker-compose exec redis redis-cli
```

#### Comandos básicos
```bash
# Set e Get
SET mykey myvalue
GET mykey

# List
LPUSH mylist value1 value2
LRANGE mylist 0 -1

# Hash
HSET myhash field1 value1
HGET myhash field1
```

#### Com client Redis-UI (opcional)
```
Para adicionar Redis-UI, edite docker-compose.yml:
redis-ui:
  image: patrikx3/p3x-redis-ui
  ports:
    - "8085:7843"
```

### MongoDB

#### Via MongoDB CLI
```bash
docker-compose exec mongodb mongo -u root -p local-dev-mongo-root-pass-change-me --authenticationDatabase admin
```

#### Mongo Express UI
```
http://localhost:8084
User: admin
Password: local-dev-mongo-express-pass-change-me
```

#### Criar coleção
```bash
docker-compose exec mongodb mongo -u root -p local-dev-mongo-root-pass-change-me --authenticationDatabase admin \
  --eval 'db.users.insertOne({name: "John", age: 30})'
```

### Node.js App

Aplicação de exemplo rodando em `http://localhost:3000`

```bash
# Ver logs
docker-compose logs -f nodejs-app

# Conectar ao container
docker-compose exec nodejs-app sh
```

## 📊 Backup e Restauração

### MySQL
```bash
# Backup
docker-compose exec mysql mysqldump -u user -plocal-dev-mysql-user-pass-change-me myapp > backup.sql

# Restaurar
docker-compose exec -T mysql mysql -u user -plocal-dev-mysql-user-pass-change-me myapp < backup.sql
```

### MongoDB
```bash
# Backup
docker-compose exec mongodb mongodump -u root -p local-dev-mongo-root-pass-change-me \
  --authenticationDatabase admin -o /tmp/backup

# Restaurar
docker-compose exec mongodb mongorestore -u root -p local-dev-mongo-root-pass-change-me \
  --authenticationDatabase admin /tmp/backup
```

## 🔧 Configuração Avançada

### Variáveis de Ambiente

Edite `docker-compose.yml`:

#### MySQL
```yaml
MYSQL_ROOT_PASSWORD: "local-dev-mysql-root-pass-change-me"
MYSQL_USER: "user"
MYSQL_PASSWORD: "local-dev-mysql-user-pass-change-me"
MYSQL_DATABASE: "myapp"
```

#### MongoDB
```yaml
MONGO_INITDB_ROOT_USERNAME: "root"
MONGO_INITDB_ROOT_PASSWORD: "local-dev-mongo-root-pass-change-me"
```

## 📝 Notas de Produção

⚠️ **IMPORTANTE**: As credenciais padrão são para **desenvolvimento apenas**.

Para produção:
1. Use `.env` para variáveis sensíveis
2. Implemente autenticação forte
3. Não exponha portas desnecessariamente
4. Use volumes separados para dados persistentes
5. Implemente backup automático

## 🛑 Parar os serviços

```bash
docker-compose down
```

Para remover dados:
```bash
docker-compose down -v
```

## 🆘 Debugging

### Verificar logs
```bash
docker-compose logs -f mysql
docker-compose logs -f redis
docker-compose logs -f mongodb
docker-compose logs -f mongo-express
```

### Conexão com erro
```bash
# Verificar se container está rodando
docker-compose ps

# Verificar logs
docker-compose logs

# Reiniciar container
docker-compose restart
```

---

**Última atualização**: Março 2026
