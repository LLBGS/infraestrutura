#!/bin/bash

set -e

# ============================================
# Configurações para execução do host
# ============================================

# Exportar credenciais AWS dummy (obrigatório para AWS CLI)
export AWS_ACCESS_KEY_ID="test"
export AWS_SECRET_ACCESS_KEY="test"
export AWS_DEFAULT_REGION="us-east-1"

# Função awslocal - compatível com execução no host e no container
# Verifica se o executável awslocal original existe (não é a função)
if ! type -P awslocal &> /dev/null; then
  # No host - definir como alias/função que chama aws com endpoint
  awslocal() {
    aws --endpoint-url=http://localhost:4566 "$@"
  }
  export -f awslocal
fi

# Validações de pré-requisitos
validate_prerequisites() {
  echo "Validando pré-requisitos..."
  
  # Verificar se LocalStack está acessível
  if ! curl -s http://localhost:4566/_localstack/health > /dev/null 2>&1; then
    echo "❌ ERRO: LocalStack não está acessível em http://localhost:4566"
    echo "   Execute: docker-compose -f compose/localstack/docker-compose.yml up -d"
    exit 1
  fi
  echo "✓ LocalStack está acessível"
  
  # Verificar se AWS CLI está instalado (apenas se não estiver no container)
  if ! command -v awslocal &> /dev/null && ! command -v aws &> /dev/null; then
    echo "❌ ERRO: AWS CLI não está instalado"
    echo "   Execute: pip install awscli-local ou aws-cli"
    exit 1
  fi
  echo "✓ AWS CLI disponível"
  
  echo "✓ Todos os pré-requisitos validados"
}

validate_prerequisites

source "$(dirname "$0")/config.sh"

echo "=========================================="
echo "Iniciando configuração do LocalStack"
echo "=========================================="

# Configurações
REGION="$AWS_REGION"
DOMAIN="$BASE_DOMAIN"
BUCKET="$MAIN_BUCKET"

# Aguarda o LocalStack estar pronto
echo "Aguardando LocalStack estar pronto..."
sleep 5

echo "=========================================="
echo "1. Configurando S3 Bucket Único"
echo "=========================================="

echo "Criando bucket principal: $BUCKET"
awslocal s3 mb "s3://$BUCKET" --region "$REGION" || true

# Configurar CORS
awslocal s3api put-bucket-cors --bucket "$BUCKET" --cors-configuration '{
  "CORSRules": [{
    "AllowedHeaders": ["*"],
    "AllowedMethods": ["GET", "HEAD"],
    "AllowedOrigins": ["*"],
    "ExposeHeaders": ["ETag"]
  }]
}'

# Configurar website (usa index.html na raiz)
awslocal s3 website "s3://$BUCKET" --index-document index.html

# Tornar público (para desenvolvimento)
awslocal s3api put-bucket-policy --bucket "$BUCKET" --policy '{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "PublicReadGetObject",
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::'"$BUCKET"'/*"
  }]
}'

# Criar um HTML placeholder para acesso direto via URL
TMP_INDEX_FILE="/tmp/localstack-mfe-index.html"
cat > "$TMP_INDEX_FILE" <<'EOF'
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>MFE Placeholder</title>
</head>
<body>
  <h1>MFE Placeholder</h1>
  <p>Deploy inicial criado pelo setup do LocalStack.</p>
</body>
</html>
EOF

# Index na raiz do bucket
awslocal s3 cp "$TMP_INDEX_FILE" "s3://$BUCKET/index.html" \
  --content-type "text/html; charset=utf-8" > /dev/null

# Criar estrutura inicial de subdiretórios para os MFEs
for mfe in "${MICROFRONTENDS[@]}"; do
  echo "Criando estrutura inicial: s3://$BUCKET/$mfe/"
  awslocal s3api put-object --bucket "$BUCKET" --key "$mfe/.keep" > /dev/null
  awslocal s3api put-object --bucket "$BUCKET" --key "$mfe/" \
    --body "$TMP_INDEX_FILE" --content-type "text/html; charset=utf-8" > /dev/null
  awslocal s3 cp "$TMP_INDEX_FILE" "s3://$BUCKET/$mfe/index.html" \
    --content-type "text/html; charset=utf-8" > /dev/null
done

rm -f "$TMP_INDEX_FILE"

echo "✓ Bucket único S3 configurado com sucesso"

echo "=========================================="
echo "2. Configurando CloudFront Distribution"
echo "=========================================="

# CloudFront requer licença Pro do LocalStack
# Para desenvolvimento local, use S3 direto
echo "⚠️  CloudFront requer licença Pro (não disponível na edição Community)"
echo "   Para desenvolvimento, acesse o S3 direto:"
echo "   - Root: http://localhost:4566/$BUCKET/root/"
echo "   - Shell: http://localhost:4566/$BUCKET/shell/"
echo "   - Call Center: http://localhost:4566/$BUCKET/call-center/"
echo "   - Call Center Legacy: http://localhost:4566/$BUCKET/call-center-legacy/"
echo ""

echo "=========================================="
echo "3. Configurando Route53"
echo "=========================================="

# Criar Hosted Zone
HOSTED_ZONE_ID=$(awslocal route53 create-hosted-zone \
  --name $DOMAIN \
  --caller-reference $(date +%s) \
  --query 'HostedZone.Id' \
  --output text)

echo "✓ Hosted Zone criada: $HOSTED_ZONE_ID para domínio $DOMAIN"

create_dns_record() {
  local subdomain=$1
  local fqdn="${subdomain}.${DOMAIN}"
  
  echo "Criando registro DNS: $fqdn"
  
  awslocal route53 change-resource-record-sets \
    --hosted-zone-id $HOSTED_ZONE_ID \
    --change-batch '{
      "Changes": [{
        "Action": "CREATE",
        "ResourceRecordSet": {
          "Name": "'$fqdn'",
          "Type": "A",
          "TTL": 300,
          "ResourceRecords": [{
            "Value": "127.0.0.1"
          }]
        }
      }]
    }'
  
  echo "✓ Registro DNS criado: $fqdn"
}

# Criar registros DNS para cada microfrontend (subdomínios lógicos)
create_dns_record "root"
create_dns_record "shell"
create_dns_record "call-center"
create_dns_record "call-center-legacy"

echo "✓ Registros Route53 configurados com sucesso"

echo "=========================================="
echo "4. Listando recursos criados"
echo "=========================================="

echo -e "\n📦 Buckets S3:"
awslocal s3 ls

echo -e "\n📂 Estrutura inicial no bucket '$BUCKET':"
for mfe in "${MICROFRONTENDS[@]}"; do
  echo "  - s3://$BUCKET/$mfe/"
done

echo -e "\n🌐 Route53 Hosted Zones:"
awslocal route53 list-hosted-zones --output text

echo -e "\n🌐 Route53 Record Sets:"
awslocal route53 list-resource-record-sets --hosted-zone-id "$HOSTED_ZONE_ID" --output text | grep ^

echo "=========================================="
echo "✅ Configuração concluída com sucesso!"
echo "=========================================="
echo ""
echo "URLs de acesso (LocalStack):"
echo "  - MFE Root:              http://root.microfrontend.local:4566"
echo "  - MFE Shell:             http://shell.microfrontend.local:4566"
echo "  - MFE Call Center:       http://call-center.microfrontend.local:4566"
echo "  - MFE Call Center Legacy: http://call-center-legacy.microfrontend.local:4566"
echo ""
echo "Bucket S3 direto (subdiretórios):"
echo "  - root: http://localhost:4566/$BUCKET/root/"
echo "  - shell: http://localhost:4566/$BUCKET/shell/"
echo "  - call-center: http://localhost:4566/$BUCKET/call-center/"
echo "  - call-center-legacy: http://localhost:4566/$BUCKET/call-center-legacy/"
echo ""
echo "Para verificar o status:"
echo "  curl http://localhost:4566/_localstack/health"
echo ""
echo "Se aparecer ERR_NAME_NOT_RESOLVED no navegador, adicione no /etc/hosts:"
echo "  127.0.0.1 root.microfrontend.local shell.microfrontend.local call-center.microfrontend.local call-center-legacy.microfrontend.local"
echo "=========================================="
