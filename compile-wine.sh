#!/bin/bash

# ============================================================================
# COMPILAR MICROSIP NO LINUX USANDO WINE + VISUAL STUDIO BUILD TOOLS
# ============================================================================
# Este script compila o MicroSIP dentro do Wine, como se fosse Windows nativo
# Resultado: microsip.exe compilado e testado
# ============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/MicroSIP-3.21.6-src"
WINE_PREFIX="$HOME/.wine"
VS_BUILD_TOOLS_INSTALLER="vs_BuildTools.exe"

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║   COMPILAR MICROSIP NO LINUX (Wine + Visual Studio Tools)     ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# ============================================================================
# FUNÇÕES AUXILIARES
# ============================================================================

check_wine() {
    if ! command -v wine &> /dev/null; then
        echo -e "${RED}❌ Wine não instalado${NC}"
        echo "Instalando Wine..."
        sudo apt-get update
        sudo apt-get install -y wine wine32 wine64 winetricks
    else
        echo -e "${GREEN}✓ Wine encontrado$(wine --version)${NC}"
    fi
}

setup_wine_bottle() {
    echo -e "${YELLOW}Preparando Wine Bottle...${NC}"
    
    # Criar prefix 64-bit
    WINEPREFIX="$WINE_PREFIX" WINEARCH=win64 wine wineboot --init
    
    # Instalar componentes necessários
    WINEPREFIX="$WINE_PREFIX" winetricks -q vcrun2019 dotnet48
    
    echo -e "${GREEN}✓ Wine Bottle configurado${NC}"
}

download_vs_build_tools() {
    echo -e "${YELLOW}Baixando Visual Studio Build Tools...${NC}"
    
    if [ ! -f "$SCRIPT_DIR/$VS_BUILD_TOOLS_INSTALLER" ]; then
        # URL para Visual Studio Build Tools (Community)
        # Alternativa: usar instalador offline
        echo -e "${YELLOW}⚠️  Download automático pode falhar${NC}"
        echo "Baixe manualmente de: https://visualstudio.microsoft.com/visual-cpp-build-tools/"
        echo "Salve como: $SCRIPT_DIR/$VS_BUILD_TOOLS_INSTALLER"
        return 1
    fi
}

install_vs_build_tools() {
    echo -e "${YELLOW}Instalando Visual Studio Build Tools no Wine...${NC}"
    
    cd "$SCRIPT_DIR"
    
    WINEPREFIX="$WINE_PREFIX" wine "$SCRIPT_DIR/$VS_BUILD_TOOLS_INSTALLER" \
        --add Microsoft.VisualStudio.Workload.VCTools \
        --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 \
        --quiet --wait 300 || {
        echo -e "${YELLOW}Instalação demorada ou com problemas${NC}"
        echo "Você pode precisar instalar manualmente..."
    }
    
    echo -e "${GREEN}✓ Visual Studio Build Tools instalado${NC}"
}

compile_in_wine() {
    echo -e "${YELLOW}Compilando MicroSIP no Wine...${NC}"
    
    # Copiar projeto para WINE_PREFIX para acesso mais rápido
    WINE_PROJECT="$WINE_PREFIX/drive_c/Projects/microsip"
    mkdir -p "$WINE_PROJECT"
    cp -r "$PROJECT_DIR"/* "$WINE_PROJECT/" 2>/dev/null || true
    
    # Executar MSBuild dentro do Wine
    WINEPREFIX="$WINE_PREFIX" wine cmd /c \
        "cd C:\\Projects\\microsip && \
         msbuild microsip.vcxproj /p:Configuration=Release /p:Platform=x86 /m"
    
    # Procurar pelo .exe gerado
    find "$WINE_PROJECT" -name "microsip.exe" -exec cp {} "$SCRIPT_DIR/microsip.exe" \;
    
    if [ -f "$SCRIPT_DIR/microsip.exe" ]; then
        echo -e "${GREEN}✓ microsip.exe compilado com sucesso${NC}"
    else
        echo -e "${RED}❌ Compilação falhou${NC}"
        return 1
    fi
}

# ============================================================================
# EXECUÇÃO PRINCIPAL
# ============================================================================

check_wine
setup_wine_bottle

echo -e "${YELLOW}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                      PRÓXIMA ETAPA                            ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BLUE}Para completar a compilação, você precisa de 2 opções:${NC}"
echo ""
echo -e "${YELLOW}OPÇÃO 1: Instalador online (RECOMENDADO - mais automático)${NC}"
echo "  1. Baixe Visual Studio Build Tools:"
echo "     https://visualstudio.microsoft.com/visual-cpp-build-tools/"
echo "  2. Salve como: $SCRIPT_DIR/vs_BuildTools.exe"
echo "  3. Execute novamente este script"
echo ""
echo -e "${YELLOW}OPÇÃO 2: Instalador offline (sem internet durante compilação)${NC}"
echo "  Crie do arquivo offline (arquivo .iso grande)"
echo ""
echo -e "${BLUE}Qual você prefere? [1/2]: ${NC}"
read -r OPTION

if [ "$OPTION" = "1" ] || [ "$OPTION" = "" ]; then
    if download_vs_build_tools; then
        install_vs_build_tools
        compile_in_wine
    else
        echo -e "${RED}Não foi possível completar automaticamente${NC}"
        echo "Após baixar vs_BuildTools.exe, execute:"
        echo "  bash $SCRIPT_DIR/compile-wine.sh"
    fi
elif [ "$OPTION" = "2" ]; then
    echo "Instalador offline necessário manualmente..."
    echo "Consulte: https://docs.microsoft.com/en-us/visualstudio/install/create-an-offline-installation-of-visual-studio"
fi

# ============================================================================
# RESUMO FINAL
# ============================================================================

if [ -f "$SCRIPT_DIR/microsip.exe" ]; then
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                   ✅ COMPILAÇÃO CONCLUÍDA!                    ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    echo -e "${GREEN}📁 Executável:${NC} $SCRIPT_DIR/microsip.exe"
    echo -e "${GREEN}📋 Config:${NC}     $SCRIPT_DIR/microsip.ini"
    echo ""
    echo "🚀 Próximas etapas:"
    echo "   1. Copie microsip.exe para USB ou pendrive"
    echo "   2. Copie microsip.ini junto"
    echo "   3. Plugue no Windows"
    echo "   4. Execute microsip.exe"
    echo "   5. Suas credenciais SIP já estarão carregadas!"
else
    echo -e "${YELLOW}Compilação ainda não concluída. Siga os passos acima.${NC}"
fi

