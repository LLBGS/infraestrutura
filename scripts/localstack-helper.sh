#!/bin/bash

# Script helper para gerenciar a infraestrutura LocalStack

set -e

LOCALSTACK_ENDPOINT="http://localhost:4566"
REGION="us-east-1"
MAIN_BUCKET="mfe-apps"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

ensure_local_hosts() {
    local HOSTS_LINE="127.0.0.1 root.microfrontend.local shell.microfrontend.local call-center.microfrontend.local call-center-legacy.microfrontend.local"

    print_info "Configurando resolução local de domínios (*.microfrontend.local)..."

    if grep -q "root.microfrontend.local" /etc/hosts 2>/dev/null; then
        print_success "Entradas já existem em /etc/hosts"
        return 0
    fi

    if [ -w /etc/hosts ]; then
        echo "$HOSTS_LINE" >> /etc/hosts
        print_success "Entradas adicionadas em /etc/hosts"
        return 0
    fi

    print_error "Sem permissão para editar /etc/hosts automaticamente"
    print_info "Execute este comando com sudo:"
    echo "sudo sh -c 'echo \"$HOSTS_LINE\" >> /etc/hosts'"
    return 1
}

check_localstack() {
    print_info "Verificando status do LocalStack..."
    
    if curl -s -f "$LOCALSTACK_ENDPOINT/_localstack/health" > /dev/null 2>&1; then
        print_success "LocalStack está rodando"
        return 0
    else
        print_error "LocalStack não está rodando"
        print_info "Execute: docker-compose -f compose/localstack/docker-compose.yml up -d"
        return 1
    fi
}

list_buckets() {
    check_localstack || return 1
    
    echo ""
    print_info "Listando buckets S3..."
    awslocal s3 ls
}

list_distributions() {
    check_localstack || return 1
    
    echo ""
    print_info "Listando distribuições CloudFront..."
    awslocal cloudfront list-distributions \
        --query 'DistributionList.Items[*].[Id,Comment,Status]' \
        --output table
}

list_dns_records() {
    check_localstack || return 1
    
    echo ""
    print_info "Listando zonas Route53..."
    ZONES=$(awslocal route53 list-hosted-zones --query 'HostedZones[*].[Id,Name]' --output text)
    
    if [ -z "$ZONES" ]; then
        print_error "Nenhuma zona Route53 encontrada"
        return 1
    fi
    
    echo "$ZONES"
    
    # Pegar o ID da primeira zona
    ZONE_ID=$(echo "$ZONES" | head -n1 | awk '{print $1}')
    
    echo ""
    print_info "Listando registros DNS da zona: $ZONE_ID"
    awslocal route53 list-resource-record-sets \
        --hosted-zone-id "$ZONE_ID" \
        --query 'ResourceRecordSets[*].[Name,Type,TTL]' \
        --output table
}

deploy_mfe() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        print_error "Uso: $0 deploy <nome-mfe> <caminho-dist>"
        print_info "Exemplo: $0 deploy shell ./mfe-shell/dist"
        return 1
    fi
    
    check_localstack || return 1
    
    local MFE_NAME=$1
    local DIST_PATH=$2
    local TARGET_PREFIX="$MFE_NAME"
    
    if [ ! -d "$DIST_PATH" ]; then
        print_error "Diretório não encontrado: $DIST_PATH"
        return 1
    fi
    
    print_info "Fazendo deploy de '$MFE_NAME' para bucket '$MAIN_BUCKET/$TARGET_PREFIX/'..."
    
    awslocal s3 sync "$DIST_PATH/" "s3://$MAIN_BUCKET/$TARGET_PREFIX/" --delete
    
    print_success "Deploy concluído!"
    print_info "Acesse em: $LOCALSTACK_ENDPOINT/$MAIN_BUCKET/$TARGET_PREFIX/"
}

upload_file() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        print_error "Uso: $0 upload <mfe-subdir> <arquivo-local>"
        print_info "Exemplo: $0 upload shell ./index.html"
        return 1
    fi
    
    check_localstack || return 1
    
    local SUBDIR=$1
    local FILE=$2
    
    if [ ! -f "$FILE" ]; then
        print_error "Arquivo não encontrado: $FILE"
        return 1
    fi
    
    local FILENAME=$(basename "$FILE")
    
    print_info "Fazendo upload de '$FILE' para '$MAIN_BUCKET/$SUBDIR/$FILENAME'..."
    
    awslocal s3 cp "$FILE" "s3://$MAIN_BUCKET/$SUBDIR/$FILENAME"
    
    print_success "Upload concluído!"
    print_info "Acesse em: $LOCALSTACK_ENDPOINT/$MAIN_BUCKET/$SUBDIR/$FILENAME"
}

list_bucket_contents() {
    if [ -z "$1" ]; then
        print_error "Uso: $0 list <mfe-subdir>"
        print_info "Exemplo: $0 list shell"
        return 1
    fi
    
    check_localstack || return 1
    
    local SUBDIR=$1
    
    print_info "Listando conteúdo de '$MAIN_BUCKET/$SUBDIR/'..."
    awslocal s3 ls "s3://$MAIN_BUCKET/$SUBDIR/" --recursive --human-readable
}

health_check() {
    check_localstack || return 1
    
    echo ""
    print_info "Status detalhado do LocalStack:"
    curl -s "$LOCALSTACK_ENDPOINT/_localstack/health" | python3 -m json.tool
}

show_urls() {
    echo ""
    echo "=========================================="
    echo "URLs da Infraestrutura de Microfrontend"
    echo "=========================================="
    echo ""
    echo "LocalStack:"
    echo "  Health Check:  $LOCALSTACK_ENDPOINT/_localstack/health"
    echo ""
    echo "Bucket único S3 (acesso por subdiretório):"
    echo "  Root:          $LOCALSTACK_ENDPOINT/$MAIN_BUCKET/root/"
    echo "  Shell:         $LOCALSTACK_ENDPOINT/$MAIN_BUCKET/shell/"
    echo "  Call Center:   $LOCALSTACK_ENDPOINT/$MAIN_BUCKET/call-center/"
    echo "  Call Center Legacy: $LOCALSTACK_ENDPOINT/$MAIN_BUCKET/call-center-legacy/"
    echo ""
    echo "Domínios (via Route53):"
    echo "  root.microfrontend.local:4566"
    echo "  shell.microfrontend.local:4566"
    echo "  call-center.microfrontend.local:4566"
    echo "  call-center-legacy.microfrontend.local:4566"
    echo "=========================================="
}

show_help() {
    echo "LocalStack Helper - Gerenciador de Infraestrutura"
    echo ""
    echo "Uso: $0 <comando> [opções]"
    echo ""
    echo "Comandos:"
    echo "  status           Verifica status do LocalStack"
    echo "  health           Mostra informações detalhadas de health"
    echo "  buckets          Lista todos os buckets S3"
    echo "  distributions    Lista distribuições CloudFront"
    echo "  dns              Lista registros DNS Route53"
    echo "  list <mfe-subdir> Lista conteúdo de um subdiretório de MFE"
    echo "  deploy <mfe> <path>  Faz deploy de um microfrontend"
    echo "  upload <mfe-subdir> <file>  Faz upload de um arquivo"
    echo "  hosts            Configura /etc/hosts para domínios locais"
    echo "  urls             Mostra todas as URLs disponíveis"
    echo "  help             Mostra esta ajuda"
    echo ""
    echo "Exemplos:"
    echo "  $0 status"
    echo "  $0 buckets"
    echo "  $0 list root"
    echo "  $0 deploy root ./mfe-root/dist"
    echo "  $0 upload shell ./index.html"
    echo ""
}

# Main
case "$1" in
    status)
        check_localstack
        ;;
    health)
        health_check
        ;;
    buckets)
        list_buckets
        ;;
    distributions)
        list_distributions
        ;;
    dns)
        list_dns_records
        ;;
    list)
        list_bucket_contents "$2"
        ;;
    deploy)
        deploy_mfe "$2" "$3"
        ;;
    upload)
        upload_file "$2" "$3"
        ;;
    hosts)
        ensure_local_hosts
        ;;
    urls)
        show_urls
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Comando inválido: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
