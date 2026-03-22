# 🔄 MIGRATION GUIDE - Reorganização da Infraestrutura

Guia para migrar de scripts/configurações antigos para a nova estrutura organizada.

## 📋 Resumo das Mudanças

A infraestrutura foi reorganizada para **melhor legibilidade, manutenção e escalabilidade**.

### Antes (Estrutura Antiga) ❌

```
infraestrutura/
├── suit-confluent-kafka.yml
├── suit-databases.yml
├── suit-localstack.yml
├── localstack-helper.sh
├── localstack-init/
│   ├── 01-setup-infrastructure.sh
│   ├── config.sh
│   └── README.md
├── README.md
├── QUICKSTART.md
.
├── .gitignore
```

### Depois (Nova Estrutura) ✅

```
infraestrutura/
├── 📚 docs/
│   ├── README.md              (conteúdo do antigo)
│   ├── QUICKSTART.md          (conteúdo do antigo)
│   └── INDEX.md               (novo - índice)
│
├── 🐳 compose/
│   ├── kafka/
│   │   ├── docker-compose.yml (era suit-confluent-kafka.yml)
│   │   └── README.md          (novo - específico)
│   ├── databases/
│   │   ├── docker-compose.yml (era suit-databases.yml)
│   │   └── README.md          (novo - específico)
│   └── localstack/
│       ├── docker-compose.yml (era suit-localstack.yml)
│       ├── README.md          (novo - específico)
│       └── init/
│           ├── 01-setup-infrastructure.sh
│           ├── config.sh
│           └── README.md      (melhorado)
│
├── 🛠️ scripts/
│   ├── localstack-helper.sh   (era localstack-helper.sh na raiz)
│   └── README.md              (novo)
│
├── 📄 Auxiliares
│   ├── README.md              (novo - índice na raiz)
│   ├── STRUCTURE.md           (novo - explicação arquitetura)
│   ├── Makefile               (novo - atalhos)
│   └── .gitignore             (melhorado)
```

## 🔀 Mapeamento de Arquivos

| Anterior | Novo | Mudança |
|----------|------|---------|
| `suit-confluent-kafka.yml` | `compose/kafka/docker-compose.yml` | ✏️ Renomeado |
| `suit-databases.yml` | `compose/databases/docker-compose.yml` | ✏️ Renomeado |
| `suit-localstack.yml` | `compose/localstack/docker-compose.yml` | ✏️ Renomeado |
| `localstack-helper.sh` | `scripts/localstack-helper.sh` | 📦 Movido |
| `localstack-init/` | `compose/localstack/init/` | 📦 Movido |
| `README.md` | `docs/README.md` | 📚 Reorganizado |
| `QUICKSTART.md` | `docs/QUICKSTART.md` | 📚 Reorganizado |
| - | `docs/INDEX.md` | ✨ Novo |
| - | `scripts/README.md` | ✨ Novo |
| - | `compose/kafka/README.md` | ✨ Novo |
| - | `compose/databases/README.md` | ✨ Novo |
| - | `compose/localstack/README.md` | ✨ Novo |
| - | `compose/localstack/init/README.md` | ✨ Melhorado |
| - | `STRUCTURE.md` | ✨ Novo |
| - | `Makefile` | ✨ Novo |
| `.gitignore` | `.gitignore` | ✏️ Melhorado |

## 💡 Mudanças de Uso

### Antes: Iniciar Kafka

```bash
docker-compose -f suit-confluent-kafka.yml up -d
```

### Depois: Iniciar Kafka

```bash
# Opção 1: Diretório específico
cd compose/kafka
docker-compose up -d

# Opção 2: Path completo
docker-compose -f compose/kafka/docker-compose.yml up -d

# Opção 3: Usando Makefile (recomendado)
make kafka
```

---

### Antes: Usar LocalStack Helper

```bash
./localstack-helper.sh status
./localstack-helper.sh buckets
```

### Depois: Usar LocalStack Helper

```bash
# Mesmo comando! LocalStack helper está em scripts/
./scripts/localstack-helper.sh status
./scripts/localstack-helper.sh buckets
```

---

### Antes: Scripts de Inicialização

Editava Files em `localstack-init/`:
```bash
vim localstack-init/01-setup-infrastructure.sh
```

### Depois: Scripts de Inicialização

Mesma coisa, mas em novo local:
```bash
vim compose/localstack/init/01-setup-infrastructure.sh
```

---

## 🔍 Verificar Mudança

Execute para confirmar que tudo funciona:

```bash
# 1. Verificar estrutura
tree compose/ docs/ scripts/

# 2. Iniciar um serviço
make localstack
sleep 30

# 3. Verificar status
curl http://localhost:4566/_localstack/health

# 4. Parar
make stop
```

## ⚠️ Pontos de Atenção

### 1. **Caminhos em Scripts**

Se tiver scripts/CI-CD que referenciam os arquivos antigos:

```bash
# ❌ Caminho antigo
docker-compose -f suit-localstack.yml up

# ✅ Novo caminho
docker-compose -f compose/localstack/docker-compose.yml up

# ✅ Melhor: Use Makefile
make localstack
```

### 2. **Referências em Documentação**

Se tiver documentação interna referenciando caminhos:

```markdown
# ❌ Antigo
Edite `localstack-init/config.sh`

# ✅ Novo
Edite `compose/localstack/init/config.sh`
```

### 3. **CI/CD Pipelines**

Se usar GitHub Actions, GitLab CI, etc:

```yaml
# ❌ Antigo
- run: docker-compose -f suit-localstack.yml up -d

# ✅ Novo
- run: make localstack
```

## 🚀 Benefícios da Nova Estrutura

✅ **Legibilidade Melhorada**
- Cada serviço em seu prório contexto
- Documentação próxima do código
- Estrutura intuitiva

✅ **Manutenção Facilitada**
- Fácil localizar código de um serviço
- Escalável para novos serviços
- Padrão consistente

✅ **Eficiência Operacional**
- Makefile com atalhos
- Scripts bem documentados
- Índice de documentação central

✅ **Desenvolvimento**
- Iniciar seletivamente (ex: apenas Kafka)
- Mudanças isoladas por serviço
- Menos conflitos em Git

## 🎯 Recomendações

### Para Novos Usuários

1. Leia `docs/README.md` para visão geral
2. Siga `docs/QUICKSTART.md` para começar
3. Consulte `docs/INDEX.md` para navegação

### Para Usuários Existentes

1. Atualize scripts/CI-CD para novos caminhos
2. Use `Makefile` em vez de comandos diretos
3. Aproveite documentação melhorada de cada serviço

### Para Manutenedores

1. Siga padrões em `STRUCTURE.md`
2. Atualize dokumentasi junto com código
3. Use convenções de naming descritas

## 📞 Suporte à Migração

Se tiver problemas:

1. **Caminho não encontrado?**
   ```bash
   find . -name "docker-compose.yml"
   ```

2. **Script não encontrado?**
   ```bash
   ls -la scripts/
   ```

3. **Comando antigo não funciona?**
   ```bash
   # Use novos caminhos ou
   make help  # Ver comandos Makefile
   ```

## ✅ Checklist de Migração

- [ ] Atualizar CI/CD com novos caminhos
- [ ] Atualizar documentação interna
- [ ] Testar inicialização de cada serviço
- [ ] Remover scripts/configs antigos (não mais necessários)
- [ ] Comunicar mudanças ao time
- [ ] Fechar issues relacionadas à estrutura

---

**Data**: Março 2026

**Próximas melhorias sugeridas**:
- [] Master docker-compose.yml em raiz
- [] CI/CD templates
- [] Terraform/Helm providers
- [] Monitoramento centralizado

Veja [STRUCTURE.md](STRUCTURE.md) para detalhes arquiteturais.
