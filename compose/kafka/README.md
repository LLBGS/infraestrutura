# ☕ Confluent Kafka Suite

Conjunto completo da Confluent Platform para streaming de dados em tempo real.

## 📋 Serviços Incluídos

| Serviço | IP | Porta | Função |
|---------|-----|-------|--------|
| **Zookeeper** | 172.25.0.11 | 2181 | Coordenação de Kafka |
| **Kafka Broker** | 172.25.0.12 | 9092 | Message Broker principal |
| **Schema Registry** | 172.25.0.13 | 8081 | Registro de schemas Avro/Protobuf |
| **Kafka Connect** | 172.25.0.14 | 8083 | Integração de dados |
| **Control Center** | 172.25.0.6 | 9021 | Interface web Kafka |
| **ksqlDB Server** | 172.25.0.7 | 8088 | SQL stream processing |
| **ksqlDB CLI** | 172.25.0.8 | - | Cliente ksqlDB |
| **ksql-datagen** | 172.25.0.9 | - | Gerador de dados teste |
| **REST Proxy** | 172.25.0.10 | 8082 | API REST para Kafka |

## 🚀 Início Rápido

### Iniciar todos os serviços Kafka

```bash
cd compose/kafka
docker-compose up -d
```

### Acessar Control Center (UI)

```
http://localhost:9021
```

### Verificar status do Kafka

```bash
# Conectar ao Kafka CLI
docker-compose exec kafka-broker kafka-topics --bootstrap-server localhost:9092 --list

# Criar um tópico
docker-compose exec kafka-broker kafka-topics --bootstrap-server localhost:9092 \
  --create --topic my-topic --partitions 3 --replication-factor 1

# Enviar dados
docker-compose exec -it kafka-broker kafka-console-producer \
  --bootstrap-server localhost:9092 --topic my-topic

# Ler dados
docker-compose exec kafka-broker kafka-console-consumer \
  --bootstrap-server localhost:9092 --topic my-topic --from-beginning
```

## 🔌 Configurações

### Endpoints de Conexão

- **Kafka Broker**: `localhost:9092`
- **Schema Registry**: `http://localhost:8081`
- **REST Proxy**: `http://localhost:8082`
- **ksqlDB**: `http://localhost:8088`
- **Control Center**: `http://localhost:9021`

### Variáveis de Ambiente

Edite `docker-compose.yml` para customizar:

```yaml
KAFKA_JVM_PERFORMANCE_OPTS: "-Xmx2G -Xms2G"
KAFKA_AUTO_CREATE_TOPICS_ENABLE: "true"
KAFKA_DELETE_TOPIC_ENABLE: "true"
```

## 📚 Recursos Úteis

- [Confluent Documentation](https://docs.confluent.io/)
- [Kafka Topics API](https://docs.confluent.io/kafka/deserialization-content-types/)
- [Control Center Guide](https://docs.confluent.io/control-center/)
- [ksqlDB Tutorial](https://docs.ksqldb.io/en/latest/tutorials/)

## 📊 Debugging

### Verificar logs
```bash
docker-compose logs -f kafka-broker
docker-compose logs -f schema-registry
docker-compose logs -f control-center
```

### Verificar conectividade
```bash
docker-compose exec kafka-broker \
  kafka-broker-api-versions --bootstrap-server localhost:9092
```

## 🛑 Parar os serviços

```bash
docker-compose down
```

Para remover imagens e volumes:
```bash
docker-compose down -v
```

---

**Última atualização**: Março 2026
