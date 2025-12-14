#!/bin/bash

# ============================================================================
# SCRIPT: Enviar MicroSIP para GitHub e Compilar Automaticamente
# ============================================================================

set -e

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║        ENVIAR MICROSIP PARA GITHUB E COMPILAR                 ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# ============================================================================
# 1. VERIFICAR SE GIT ESTÁ INSTALADO
# ============================================================================

if ! command -v git &> /dev/null; then
    echo -e "${RED}❌ Git não instalado${NC}"
    echo "Instalando..."
    sudo apt-get update && sudo apt-get install -y git
fi

cd "$SCRIPT_DIR"

# ============================================================================
# 2. VERIFICAR SE REPOSITÓRIO JÁ EXISTE
# ============================================================================

if [ ! -d ".git" ]; then
    echo -e "${YELLOW}[1/4] Inicializando repositório Git...${NC}"
    
    # Perguntar dados do usuário
    echo -e "${BLUE}Qual seu email do GitHub?${NC}"
    read -r GIT_EMAIL
    
    echo -e "${BLUE}Qual seu nome de usuário no GitHub?${NC}"
    read -r GIT_NAME
    
    echo -e "${BLUE}Qual o nome do repositório (ex: microsip)?${NC}"
    read -r REPO_NAME
    
    # Configurar Git
    git config --global user.email "$GIT_EMAIL"
    git config --global user.name "$GIT_NAME"
    
    # Inicializar repositório
    git init
    git add -A
    git commit -m "🎉 MicroSIP com SIP pré-configurado e URL oculta"
    git branch -M main
    
    # Configurar remoto
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                   CONFIGURAR REPOSITÓRIO REMOTO                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    echo -e "${YELLOW}Siga os passos:${NC}"
    echo ""
    echo "1. Abra https://github.com/new"
    echo "2. Nome do repositório: $REPO_NAME"
    echo "3. Descrição: MicroSIP compilado para Windows com SIP pré-configurado"
    echo "4. Deixe como **PUBLIC** (necessário para GitHub Actions)"
    echo "5. Clique em 'Create repository'"
    echo ""
    echo -e "${BLUE}Pressione ENTER quando terminar...${NC}"
    read -r
    
    echo -e "${BLUE}Digite a URL do repositório (ex: https://github.com/seu-usuario/$REPO_NAME.git):${NC}"
    read -r REMOTE_URL
    
    git remote add origin "$REMOTE_URL"
    
    echo -e "${GREEN}✓ Repositório configurado${NC}"
else
    echo -e "${GREEN}✓ Repositório Git já existe${NC}"
fi

# ============================================================================
# 3. FAZER COMMIT E PUSH
# ============================================================================

echo -e "${YELLOW}[2/4] Fazendo commit e push...${NC}"

# Verificar mudanças
if [ -n "$(git status --porcelain)" ]; then
    git add -A
    git commit -m "🔄 Atualização: compilação automática via GitHub Actions"
    echo -e "${GREEN}✓ Commit criado${NC}"
else
    echo -e "${YELLOW}Nenhuma mudança para fazer commit${NC}"
fi

# Fazer push
if git push -u origin main 2>&1 | grep -q "Everything up-to-date\|Branch.*is now tracking"; then
    echo -e "${GREEN}✓ Push realizado${NC}"
else
    echo -e "${YELLOW}⚠️  Push pode ter tido problemas${NC}"
    echo "Verifique a URL do repositório"
fi

# ============================================================================
# 4. ATIVAR GITHUB ACTIONS
# ============================================================================

echo -e "${YELLOW}[3/4] Ativando GitHub Actions...${NC}"

REMOTE_URL=$(git remote get-url origin)
GITHUB_URL="${REMOTE_URL%.git}"
GITHUB_URL="${GITHUB_URL#*github.com/}"

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║              ATIVAR GITHUB ACTIONS (PASSO MANUAL)              ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${YELLOW}Abra este link e siga os passos:${NC}"
echo "https://github.com/$GITHUB_URL/settings/actions"
echo ""
echo "1. Clique em 'Actions' → 'General'"
echo "2. Em 'Actions permissions', selecione:"
echo "   ☑ 'Allow all actions and reusable workflows'"
echo "3. Clique em 'Save'"
echo ""
echo -e "${BLUE}Pressione ENTER quando terminar...${NC}"
read -r

echo -e "${GREEN}✓ GitHub Actions ativado${NC}"

# ============================================================================
# 5. DISPARAR COMPILAÇÃO
# ============================================================================

echo -e "${YELLOW}[4/4] Disparando compilação...${NC}"

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                   COMPILAÇÃO EM PROGRESSO                     ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo "Abra este link para acompanhar:"
echo "https://github.com/$GITHUB_URL/actions"
echo ""
echo "A compilação deve começar em poucos segundos..."
echo ""
echo -e "${YELLOW}Tempo esperado: 5-10 minutos${NC}"
echo ""
echo "Quando terminar, procure por 'microsip-windows' em Artifacts"

# ============================================================================
# RESUMO FINAL
# ============================================================================

echo -e "${GREEN}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                 ✅ CONFIGURAÇÃO CONCLUÍDA!                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${GREEN}📁 Repositório:${NC} https://github.com/$GITHUB_URL"
echo -e "${GREEN}🔨 Builds:${NC}      https://github.com/$GITHUB_URL/actions"
echo ""
echo "Próximas vezes que você fazer push, a compilação será automática!"
echo ""
echo "🚀 Para fazer novo build:"
echo "   git add -A"
echo "   git commit -m 'Descrição da mudança'"
echo "   git push"
echo ""

