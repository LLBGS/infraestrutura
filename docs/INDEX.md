# 📚 Documentação

Documentação completa da infraestrutura de desenvolvimento.

## 📋 Índice de Documentação

### 1. [README.md](README.md) - Documentação Principal
Visão geral completa do projeto, estrutura de serviços e início rápido.

**Contém:**
- 📦 Visão geral dos serviços incluídos
- 🎯 Detalhes de cada componente
- ⚡ Guia rápido
- 🔧 Configurações básicas

**Para:** Entender o que é o projeto e o que tem disponível

---

### 2. [QUICKSTART.md](QUICKSTART.md) - Guia de Início Rápido
Instruções passo-a-passo para iniciar seus primeiros containers.

**Contém:**
- 🚀 Como iniciar LocalStack
- ✅ Verificação de status
- 📊 Visualizar recursos criados
- 🎯 Deploy de primeiro microfrontend

**Para:** Começar a usar a infraestrutura em minutos

---

## 🗂️ Documentação por Componente

### Confluent Kafka Suite
📍 [`compose/kafka/README.md`](../compose/kafka/README.md)

- Visão geral de todos os serviços Kafka
- Inicialização e verificação
- Conexão com cliente
- Exemplos de uso (criar tópicos, enviar/receber dados)
- Debugging

### Database Suite
📍 [`compose/databases/README.md`](../compose/databases/README.md)

- MySQL 8 - Conexão e uso
- Redis - Comandos básicos
- MongoDB - Operações e URI
- Mongo Express - Interface web
- Backup e restauração
- Configuração avançada

### LocalStack - AWS Local
📍 [`compose/localstack/README.md`](../compose/localstack/README.md)

- Serviços AWS emulados (S3, CloudFront, Route53)
- Estrutura de buckets
- Uso do helper script
- Configuração de cliente AWS
- Casos de uso comuns
- Deploy de microfrontends

### Scripts de Inicialização LocalStack
📍 [`compose/localstack/init/README.md`](../compose/localstack/init/README.md)

- Como os scripts funcionam
- Configuração em `config.sh`
- O que é configurado automaticamente
- Personalização e extensão
- Debugging de scripts

### Scripts Utilitários
📍 [`scripts/README.md`](../scripts/README.md)

- localstack-helper.sh - Comandos e exemplos
- Verificação de saúde
- Deploy de MFEs
- Integration CI/CD
- Troubleshooting

---

## 🎯 Roteiros Recomendados

### 1️⃣ Para Novos Usuários

1. Ler [README.md](README.md)
2. Seguir [QUICKSTART.md](QUICKSTART.md)
3. Explorar documentação do serviço de interesse

### 2️⃣ Para Desenvolvedores de MicroFrontends

1. [QUICKSTART.md](QUICKSTART.md) - Setup inicial
2. [`compose/localstack/README.md`](../compose/localstack/README.md) - Deploy
3. [`scripts/README.md`](../scripts/README.md) - Automatizar deploys

### 3️⃣ Para Trabalhar com Kafka

1. [`compose/kafka/README.md`](../compose/kafka/README.md)
2. Control Center web UI: http://localhost:9021
3. Exemplos de tópicos e fluxos

### 4️⃣ Para Trabalhar com Databases

1. [`compose/databases/README.md`](../compose/databases/README.md)
2. Client externo (MySQL Workbench, DBeaver, MongoDB Compass)
3. Mongo Express web UI: http://localhost:8084

---

## 🔗 Links Rápidos

### Documentação Oficial
- [Confluent Kafka Documentation](https://docs.confluent.io/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [Redis Documentation](https://redis.io/documentation)
- [MongoDB Documentation](https://docs.mongodb.com/)
- [LocalStack Documentation](https://docs.localstack.cloud/)

### Ferramentas Recomendadas
- [DBeaver](https://dbeaver.io/) - Database client universal
- [MongoDB Compass](https://www.mongodb.com/products/compass) - MongoDB UI
- [Postman](https://www.postman.com/) - API testing
- [Redis Commander](https://github.com/joeferner/redis-commander) - Redis UI

---

## ❓ FAQ

### Como iniciar apenas um serviço?

```bash
# Kafka apenas
cd compose/kafka && docker-compose up -d

# Databases apenas
cd compose/databases && docker-compose up -d

# LocalStack apenas
cd compose/localstack && docker-compose up -d
```

### Como parar tudo rapidamente?

```bash
# De qualquer diretório
docker ps -q | xargs docker stop
```

### Como remover todos os dados?

```bash
# De cada diretório
docker-compose down -v

# Ou manualmente
rm -rf compose/localstack/localstack-data/
```

### Posso mudar as credenciais padrão?

Sim! Edite o `docker-compose.yml` de cada serviço antes de iniciar.

### Como acessar de outro computador?

Mude `localhost` para o IP da máquina onde está rodando Docker:

```
http://192.168.1.100:4566  (em vez de localhost:4566)
```

---

## 🆘 Precisa de Ajuda?

1. **Erro ao iniciar?** → Ver logs: `docker-compose logs -f`
2. **Conexão recusada?** → Verificar status: `docker ps`
3. **Recurso não criado?** → Re-executar init scripts
4. **Problema específico?** → Ver README do componente

---

## 📞 Contato e Suporte

Para problemas específicos ou dúvidas:

1. Verificar documentação do componente relevante
2. Consultar logs: `docker-compose logs <service>`
3. Tentar reproduzir em container isolado
4. Contactar time de DevOps/Infraestrutura

---

**Última atualização**: Março 2026

*Estrutura de documentação criada para > facilitar navegação e descoberta*
