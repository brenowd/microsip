#!/bin/bash

# Script auxiliar para facilitar o workflow Linux -> Windows

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║  MicroSIP Builder - Workflow Helper                 ║"
echo "║  Linux → Windows Compilation                        ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Menu
echo -e "${YELLOW}Escolha uma opção:${NC}"
echo ""
echo "1) Verificar pré-requisitos (Docker)"
echo "2) Compilar MicroSIP (Docker)"
echo "3) Preparar arquivos para Windows"
echo "4) Gerar relatório de build"
echo "5) Ver status dos arquivos"
echo "6) Limpar build anterior"
echo ""

read -p "Digite o número (1-6): " option

case $option in
    1)
        echo -e "${BLUE}[1] Verificando Docker...${NC}"
        if command -v docker &> /dev/null; then
            echo -e "${GREEN}✓ Docker encontrado$(docker --version)${NC}"
        else
            echo -e "${RED}✗ Docker NÃO encontrado${NC}"
            echo "Instale com: sudo apt-get install docker.io"
            exit 1
        fi
        
        if docker ps &> /dev/null; then
            echo -e "${GREEN}✓ Docker funcionando${NC}"
        else
            echo -e "${YELLOW}⚠ Docker precisa ser iniciado ou você não tem permissão${NC}"
            echo "Tente: sudo systemctl start docker"
            echo "Ou adicione ao grupo: sudo usermod -aG docker \$USER"
            exit 1
        fi
        echo -e "${GREEN}✓ Tudo pronto para compilar!${NC}"
        ;;
    
    2)
        echo -e "${BLUE}[2] Compilando MicroSIP...${NC}"
        if [ ! -f "build.sh" ]; then
            echo -e "${RED}✗ build.sh não encontrado${NC}"
            exit 1
        fi
        
        echo -e "${YELLOW}⏱ Isso pode levar 15-30 minutos...${NC}"
        ./build.sh docker
        
        if [ -f "MicroSIP-3.21.6-src/x64/Release/microsip.exe" ]; then
            echo -e "${GREEN}✓ Compilação concluída!${NC}"
            ls -lh MicroSIP-3.21.6-src/x64/Release/microsip.exe
        else
            echo -e "${RED}✗ microsip.exe não foi gerado${NC}"
            exit 1
        fi
        ;;
    
    3)
        echo -e "${BLUE}[3] Preparando arquivos para Windows...${NC}"
        
        PREP_DIR="microsip-build-$(date +%Y%m%d-%H%M%S)"
        mkdir -p "$PREP_DIR"
        
        if [ -f "MicroSIP-3.21.6-src/x64/Release/microsip.exe" ]; then
            cp MicroSIP-3.21.6-src/x64/Release/microsip.exe "$PREP_DIR/"
            echo -e "${GREEN}✓ Copiado: microsip.exe${NC}"
        else
            echo -e "${RED}✗ microsip.exe não encontrado${NC}"
            exit 1
        fi
        
        if [ -f "microsip_default.ini" ]; then
            cp microsip_default.ini "$PREP_DIR/"
            echo -e "${GREEN}✓ Copiado: microsip_default.ini${NC}"
        fi
        
        echo ""
        echo -e "${YELLOW}Pasta pronta:${NC} $PREP_DIR"
        echo "Copie esta pasta para USB, Git ou Windows:"
        echo ""
        echo "Opções:"
        echo "• USB: cp -r $PREP_DIR /media/usb/"
        echo "• TAR: tar -czf $PREP_DIR.tar.gz $PREP_DIR"
        echo "• Git: git add && git commit && git push"
        ;;
    
    4)
        echo -e "${BLUE}[4] Gerando relatório de build...${NC}"
        echo ""
        echo "=== ARQUIVO DE CONFIGURAÇÃO ===" 
        if [ -f "microsip_default.ini" ]; then
            echo -e "${GREEN}✓ microsip_default.ini${NC}"
            echo "  Dados configurados:"
            grep -E "^server=|^username=|^domain=" microsip_default.ini | sed 's/^/    /'
        fi
        echo ""
        
        echo "=== EXECUTÁVEL ===" 
        if [ -f "MicroSIP-3.21.6-src/x64/Release/microsip.exe" ]; then
            echo -e "${GREEN}✓ microsip.exe${NC}"
            ls -lh MicroSIP-3.21.6-src/x64/Release/microsip.exe | awk '{print "    Tamanho:", $5, "| Data:", $6, $7, $8}'
        else
            echo -e "${YELLOW}⚠ Não compilado ainda${NC}"
        fi
        echo ""
        
        echo "=== CÓDIGO MODIFICADO ===" 
        if grep -q "\[PRE-CONFIG\]" MicroSIP-3.21.6-src/settings.cpp; then
            echo -e "${GREEN}✓ settings.cpp (modificado com suporte a pré-config)${NC}"
        fi
        echo ""
        ;;
    
    5)
        echo -e "${BLUE}[5] Status dos arquivos...${NC}"
        echo ""
        echo "Estrutura do projeto:"
        echo ""
        [ -f "build.sh" ] && echo -e "  ${GREEN}✓${NC} build.sh" || echo -e "  ${RED}✗${NC} build.sh"
        [ -f "Dockerfile.build" ] && echo -e "  ${GREEN}✓${NC} Dockerfile.build" || echo -e "  ${RED}✗${NC} Dockerfile.build"
        [ -f "microsip_default.ini" ] && echo -e "  ${GREEN}✓${NC} microsip_default.ini" || echo -e "  ${RED}✗${NC} microsip_default.ini"
        [ -f "MicroSIP-3.21.6-src/settings.cpp" ] && echo -e "  ${GREEN}✓${NC} MicroSIP-3.21.6-src/settings.cpp" || echo -e "  ${RED}✗${NC} MicroSIP-3.21.6-src/settings.cpp"
        echo ""
        
        echo "Executáveis:"
        [ -f "MicroSIP-3.21.6-src/x64/Release/microsip.exe" ] && echo -e "  ${GREEN}✓${NC} microsip.exe" || echo -e "  ${YELLOW}⚠${NC} microsip.exe (compile com 'build.sh docker')"
        echo ""
        ;;
    
    6)
        echo -e "${BLUE}[6] Limpando builds anteriores...${NC}"
        if [ -d "MicroSIP-3.21.6-src/x64" ]; then
            rm -rf MicroSIP-3.21.6-src/x64
            echo -e "${GREEN}✓ Removido: x64/Release${NC}"
        fi
        if [ -d "MicroSIP-3.21.6-src/Debug" ]; then
            rm -rf MicroSIP-3.21.6-src/Debug
            echo -e "${GREEN}✓ Removido: Debug${NC}"
        fi
        echo -e "${GREEN}✓ Limpeza concluída${NC}"
        ;;
    
    *)
        echo -e "${RED}Opção inválida${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}Concluído!${NC}"
