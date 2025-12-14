#!/bin/bash

# ============================================================================
# MENU INTERATIVO: Compilar MicroSIP no Linux para Windows
# ============================================================================

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

clear

# Banner
echo -e "${CYAN}"
cat << 'EOF'

╔══════════════════════════════════════════════════════════════════════╗
║                                                                      ║
║  🚀 MICROSIP BUILDER - LINUX TO WINDOWS COMPILER                   ║
║                                                                      ║
║  Compilar MicroSIP no Linux para rodar no Windows                  ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝

EOF
echo -e "${NC}"

# Status das modificações
echo -e "${GREEN}✅ STATUS DAS MODIFICAÇÕES:${NC}"
echo ""
echo "   ✓ microsip_default.ini (SIP pré-configurado)"
echo "   ✓ settings.cpp (suporta auto-carregamento)"
echo "   ✓ mainDlg.cpp (URL oculta nas chamadas)"
echo ""

# Menu
echo -e "${YELLOW}═══════════════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}ESCOLHA UMA OPÇÃO:${NC}"
echo ""
echo -e "${CYAN}1)${NC} GitHub Actions (RECOMENDADO)"
echo "   ├─ Compila na nuvem"
echo "   ├─ 5-10 minutos de espera"
echo "   ├─ Sem sobrecarregar seu PC"
echo "   └─ Melhor para Celeron"
echo ""
echo -e "${CYAN}2)${NC} Wine Local (Alternativa)"
echo "   ├─ Compila no seu Linux"
echo "   ├─ 30-60 minutos (primeira vez)"
echo "   ├─ Precisa Visual Studio Build Tools"
echo "   └─ Para máquinas potentes"
echo ""
echo -e "${CYAN}3)${NC} Ler Guia Completo"
echo "   └─ Documentação detalhada em português"
echo ""
echo -e "${CYAN}4)${NC} Sair"
echo ""
echo -e "${YELLOW}═══════════════════════════════════════════════════════════════════════${NC}"
echo -n "Digite sua opção [1-4]: "
read -r OPTION

case $OPTION in
    1)
        echo ""
        echo -e "${BLUE}Iniciando GitHub Actions Setup...${NC}"
        echo ""
        cd "$SCRIPT_DIR"
        bash ./github-setup.sh
        ;;
    2)
        echo ""
        echo -e "${BLUE}Iniciando Compilação Wine Local...${NC}"
        echo ""
        cd "$SCRIPT_DIR"
        bash ./compile-wine.sh
        ;;
    3)
        echo ""
        cd "$SCRIPT_DIR"
        less COMPILAR_NO_LINUX.md 2>/dev/null || cat COMPILAR_NO_LINUX.md
        ;;
    4)
        echo ""
        echo -e "${YELLOW}Saindo...${NC}"
        exit 0
        ;;
    *)
        echo -e "${RED}❌ Opção inválida${NC}"
        exit 1
        ;;
esac

# Resumo final
echo ""
echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════════════════════════════╗"
echo "║                    ✅ PROCESS FINISHED                             ║"
echo "╚══════════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

