#!/bin/bash
# Script de Migração Automática - ETL Matrícula Escolar
# Gerado em: 23/07/2025 14:19:16

set -e  # Parar em caso de erro

echo "🚀 INICIANDO MIGRAÇÃO PARA ESTRUTURA GITHUB"
echo "============================================="

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Função para log
log_step() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Verificar se estamos no diretório correto
if [ ! -f "ocr_main.py" ] && [ ! -f "database_manager.py" ]; then
    log_error "Este script deve ser executado no diretório do projeto!"
    exit 1
fi

# PASSO 1: Backup
log_step "PASSO 1: Criando backup..."
BACKUP_DIR="backup_projeto_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"
cp -r . "$BACKUP_DIR/" 2>/dev/null || true
log_step "Backup criado em: $BACKUP_DIR"

# PASSO 2: Criar estrutura
log_step "PASSO 2: Criando nova estrutura..."
mkdir -p src/core src/ui src/utils
mkdir -p data docs tests configs scripts
mkdir -p docs/examples docs/images
log_step "Estrutura de pastas criada"

# PASSO 3: Mover arquivos principais (Core)
log_step "PASSO 3: Movendo arquivos principais..."
for file in database_manager.py data_extractor.py excel_handler.py enhanced_ocr_cleaner.py document_classifier.py; do
    [ -f "$file" ] && mv "$file" src/core/ && echo "  → $file → src/core/"
done

# Mover utilitários
for file in diagnostico_sistema.py utils.py helpers.py; do
    [ -f "$file" ] && mv "$file" src/utils/ && echo "  → $file → src/utils/"
done

# Mover arquivos de dados
find . -maxdepth 1 -name "*.db" -exec mv {} data/ \; 2>/dev/null || true
find . -maxdepth 1 -name "*.sqlite" -exec mv {} data/ \; 2>/dev/null || true

# Mover testes
find . -maxdepth 1 -name "test_*.py" -exec mv {} tests/ \; 2>/dev/null || true
find . -maxdepth 1 -name "*_test.py" -exec mv {} tests/ \; 2>/dev/null || true

log_step "Arquivos movidos com sucesso"

# PASSO 4: Criar arquivos GitHub
log_step "PASSO 4: Criando arquivos GitHub..."

# Criar __init__.py files
touch src/__init__.py src/core/__init__.py src/ui/__init__.py src/utils/__init__.py

# Renomear main se necessário
if [ -f "ocr_main.py" ] && [ ! -f "main.py" ]; then
    mv ocr_main.py main.py
    log_step "ocr_main.py renomeado para main.py"
fi

log_step "Arquivos GitHub prontos para criação manual"

# PASSO 5: Verificar estrutura
log_step "PASSO 5: Verificando nova estrutura..."
echo "📁 Estrutura criada:"
tree -I '__pycache__|*.pyc|.git' -L 3 2>/dev/null || find . -type d -not -path './.git*' -not -path './__pycache__*' | head -20

# PASSO 6: Próximos passos
echo ""
echo "🎉 MIGRAÇÃO BÁSICA CONCLUÍDA!"
echo "================================"
echo ""
echo "📋 PRÓXIMOS PASSOS MANUAIS:"
echo "1. Revisar imports quebrados em src/"
echo "2. Criar README.md, requirements.txt, etc."
echo "3. Testar sistema: python main.py"
echo "4. Inicializar Git: git init"
echo "5. Fazer primeiro commit"
echo ""
echo "🔄 ROLLBACK (se necessário):"
echo "   cp -r $BACKUP_DIR/. ."
echo "   rm -rf src data docs tests configs scripts"
echo ""
log_step "Migração completa! Backup disponível em: $BACKUP_DIR"
