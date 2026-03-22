# Makefile - Atalhos para Infraestrutura

.PHONY: help kafka databases localstack unleash all stop clean logs status unleash-setup unleash-logs

help:
	@echo "🚀 Infraestrutura - Comandos Disponíveis"
	@echo ""
	@echo "Iniciar serviços:"
	@echo "  make kafka          - Inicia Confluent Kafka"
	@echo "  make databases      - Inicia MySQL, Redis, MongoDB"
	@echo "  make localstack     - Inicia LocalStack (AWS local)"
	@echo "  make unleash        - Inicia Unleash (Feature Toggle & Canary)"
	@echo "  make all            - Inicia todos os serviços"
	@echo ""
	@echo "Unleash:"
	@echo "  make unleash        - Inicia Unleash + PostgreSQL"
	@echo "  make unleash-setup  - Configura features, canary e contexts"
	@echo "  make unleash-logs   - Ver logs do Unleash"
	@echo ""
	@echo "Gerenciamento:"
	@echo "  make status         - Mostra status de todos containers"
	@echo "  make logs [SRC=*]   - Ver logs (SRC: kafka, databases, localstack, unleash, ou *)"
	@echo "  make stop           - Para todos os containers"
	@echo "  make clean          - Remove containers (mantém dados)"
	@echo "  make clean-all      - Remove containers E dados"
	@echo ""
	@echo "Exemplos:"
	@echo "  make logs SRC=kafka"
	@echo "  make unleash-setup"
	@echo "  make all"
	@echo "  make help"

# Serviços individuais
kafka:
	@echo "▶️  Iniciando Kafka..."
	cd compose/kafka && docker-compose up -d
	@echo "✅ Kafka iniciado"

databases:
	@echo "▶️  Iniciando Databases..."
	cd compose/databases && docker-compose up -d
	@echo "✅ Databases iniciado"

localstack:
	@echo "▶️  Iniciando LocalStack..."
	cd compose/localstack && docker-compose up -d
	@echo "⏳ Aguardando inicialização (~30s)..."
	sleep 30
	@echo "✅ LocalStack iniciado"

unleash:
	@echo "▶️  Iniciando Unleash..."
	cd compose/unleash && docker-compose up -d
	@echo "⏳ Aguardando inicialização (~15s)..."
	sleep 15
	@echo "✅ Unleash iniciado"
	@echo "🌐 Acesse: http://localhost:3001"
	@echo "💡 Execute 'make unleash-setup' para configurar features de exemplo"

unleash-setup:
	@echo "🔧 Configurando Unleash..."
	cd compose/unleash/init && bash 01-setup-features.sh
	@echo ""

unleash-logs:
	@echo "📋 Logs do Unleash..."
	cd compose/unleash && docker-compose logs -f
all:
	@echo "▶️  Iniciando todos os serviços..."
	cd compose/kafka && docker-compose up -d
	cd compose/databases && docker-compose up -d
	cd compose/localstack && docker-compose up -d
	cd compose/unleash && docker-compose up -d
	@echo "⏳ Aguardando inicialização..."
	sleep 30
	@echo "✅ Todos os serviços iniciados"
	@echo ""
	@echo "📊 Acesso aos serviços:"
	@echo "   Kafka Control Center: http://localhost:9021"
	@echo "   Mongo Express: http://localhost:8084"
	@echo "   Unleash: http://localhost:3001"

# Status
status:
	@echo "📊 Status dos Serviços:"
	docker ps --filter "label!=none" --format "table {{.Names}}\t{{.Status}}"

# Logs
logs:
	@echo "📋 Logs de Docker Compose..."
	@SRC=${SRC:-*}; \
	if [ "$$SRC" = "*" ]; then \
		echo "Logs de todos os serviços (Ctrl+C para sair)"; \
		docker-compose -f compose/kafka/docker-compose.yml -f compose/databases/docker-compose.yml -f compose/localstack/docker-compose.yml -f compose/unleash/docker-compose.yml logs -f; \
	elif [ "$$SRC" = "kafka" ]; then \
		cd compose/kafka && docker-compose logs -f; \
	elif [ "$$SRC" = "databases" ]; then \
		cd compose/databases && docker-compose logs -f; \
	elif [ "$$SRC" = "localstack" ]; then \
		cd compose/localstack && docker-compose logs -f; \
	elif [ "$$SRC" = "unleash" ]; then \
		cd compose/unleash && docker-compose logs -f; \
	else \
		echo "Fonte desconhecida: $$SRC"; \
	fi

# Parar serviços
stop:
	@echo "⏹️  Parando todos os containers..."
	docker-compose -f compose/kafka/docker-compose.yml stop 2>/dev/null || true
	docker-compose -f compose/databases/docker-compose.yml stop 2>/dev/null || true
	docker-compose -f compose/localstack/docker-compose.yml stop 2>/dev/null || true
	docker-compose -f compose/unleash/docker-compose.yml stop 2>/dev/null || true
	@echo "✅ Todos os containers parados"

# Limpar (sem remover dados)
clean:
	@echo "🧹 Removendo containers (dados persistidos)..."
	docker-compose -f compose/kafka/docker-compose.yml down 2>/dev/null || true
	docker-compose -f compose/databases/docker-compose.yml down 2>/dev/null || true
	docker-compose -f compose/localstack/docker-compose.yml down 2>/dev/null || true
	docker-compose -f compose/unleash/docker-compose.yml down 2>/dev/null || true
	@echo "✅ Containers removidos"

# Limpar tudo (incluindo dados)
clean-all: clean
	@echo "☢️  Removendo dados persistidos..."
	rm -rf compose/localstack/localstack-data/
	rm -rf compose/databases/data/ 2>/dev/null || true
	rm -rf compose/kafka/data/ 2>/dev/null || true
	@echo "✅ Dados removidos"

# Verificar status LocalStack
localstack-status:
	@echo "🔍 Verificando LocalStack..."
	@curl -s http://localhost:4566/_localstack/health | jq . 2>/dev/null || echo "❌ LocalStack não está respondendo"

# Deploy LocalStack helper
localstack-buckets:
	@echo "📦 Buckets S3:"
	./scripts/localstack-helper.sh buckets

localstack-urls:
	@echo "🌐 URLs disponíveis:"
	./scripts/localstack-helper.sh urls

# Atalhos rápidos
.DEFAULT_GOAL := help
