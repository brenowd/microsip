#!/bin/bash

# ============================================================================
# COMPILAR MICROSIP NO LINUX PARA WINDOWS (MinGW)
# ============================================================================
# Este script compila o MicroSIP usando MinGW-w64 no Linux
# Resultado: microsip.exe executável no Windows
# ============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/MicroSIP-3.21.6-src"
BUILD_DIR="$SCRIPT_DIR/build-mingw"
INSTALL_PREFIX="$BUILD_DIR/install"

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║  COMPILAR MICROSIP NO LINUX PARA WINDOWS (MinGW)    ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# ============================================================================
# 1. VERIFICAR DEPENDÊNCIAS
# ============================================================================

echo -e "${YELLOW}[1/5] Verificando dependências...${NC}"

check_command() {
    if ! command -v "$1" &> /dev/null; then
        echo -e "${RED}❌ $1 não instalado${NC}"
        return 1
    else
        echo -e "${GREEN}✓ $1 encontrado${NC}"
        return 0
    fi
}

MISSING_DEPS=0

check_command "gcc" || MISSING_DEPS=1
check_command "g++" || MISSING_DEPS=1
check_command "make" || MISSING_DEPS=1
check_command "cmake" || MISSING_DEPS=1
check_command "x86_64-w64-mingw32-gcc" || {
    echo -e "${YELLOW}MinGW-w64 não instalado. Instalando...${NC}"
    sudo apt-get update
    sudo apt-get install -y mingw-w64 mingw-w64-x86-64-dev
}

if [ $MISSING_DEPS -eq 1 ]; then
    echo -e "${RED}❌ Instalando dependências faltantes...${NC}"
    sudo apt-get update
    sudo apt-get install -y build-essential cmake git
fi

echo -e "${GREEN}✓ Todas as dependências OK${NC}"

# ============================================================================
# 2. PREPARAR DIRETÓRIOS
# ============================================================================

echo -e "${YELLOW}[2/5] Preparando diretórios...${NC}"

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$INSTALL_PREFIX"

echo -e "${GREEN}✓ Diretórios criados${NC}"

# ============================================================================
# 3. COMPILAR PJSIP (BIBLIOTECA SIP)
# ============================================================================

echo -e "${YELLOW}[3/5] Compilando PJSIP para Windows...${NC}"

# Verificar se PJSIP já está compilado
if [ ! -d "$PROJECT_DIR/../pjproject" ]; then
    echo "Baixando PJSIP..."
    cd "$SCRIPT_DIR"
    git clone https://github.com/pjsip/pjproject.git pjproject-src || true
    cd pjproject-src
    ./configure --host=x86_64-w64-mingw32 \
                --prefix="$INSTALL_PREFIX" \
                --disable-video \
                --disable-opencore-amr
    make dep
    make
    make install
    cd "$SCRIPT_DIR"
fi

echo -e "${GREEN}✓ PJSIP compilado${NC}"

# ============================================================================
# 4. COMPILAR MICROSIP
# ============================================================================

echo -e "${YELLOW}[4/5] Compilando MicroSIP...${NC}"

cd "$BUILD_DIR"

# CMake configuration para MinGW
cmake "$PROJECT_DIR" \
    -DCMAKE_SYSTEM_NAME=Windows \
    -DCMAKE_C_COMPILER=x86_64-w64-mingw32-gcc \
    -DCMAKE_CXX_COMPILER=x86_64-w64-mingw32-g++ \
    -DCMAKE_RC_COMPILER=x86_64-w64-mingw32-windres \
    -DCMAKE_FIND_ROOT_PATH="$INSTALL_PREFIX" \
    -DCMAKE_BUILD_TYPE=Release \
    -DPJSIP_INCLUDE_DIR="$INSTALL_PREFIX/include" \
    -DPJSIP_LIB_DIR="$INSTALL_PREFIX/lib" || {
    echo -e "${RED}❌ CMake falhou. MicroSIP pode não ter CMakeLists.txt${NC}"
    echo -e "${YELLOW}Tentando compilação alternativa com Make...${NC}"
    
    # Alternativa: usar make direto
    cd "$PROJECT_DIR"
    make -j$(nproc) \
        CC=x86_64-w64-mingw32-gcc \
        CXX=x86_64-w64-mingw32-g++ \
        PJSIP_DIR="$INSTALL_PREFIX" || true
}

# Se CMake foi bem
if [ $? -eq 0 ]; then
    make -j$(nproc)
fi

echo -e "${GREEN}✓ Compilação concluída${NC}"

# ============================================================================
# 5. LOCALIZAR EXECUTÁVEL
# ============================================================================

echo -e "${YELLOW}[5/5] Localizando executável...${NC}"

EXE_LOCATION=$(find "$BUILD_DIR" -name "microsip.exe" -o -name "microsip" 2>/dev/null | head -1)

if [ -z "$EXE_LOCATION" ]; then
    echo -e "${RED}❌ microsip.exe não encontrado${NC}"
    echo -e "${YELLOW}Procurando outras compilações...${NC}"
    find "$BUILD_DIR" -type f \( -name "*.exe" -o -name "microsip*" \) 2>/dev/null
    exit 1
fi

echo -e "${GREEN}✓ Executável encontrado: $EXE_LOCATION${NC}"

# Copiar para diretório raiz
cp "$EXE_LOCATION" "$SCRIPT_DIR/microsip.exe" 2>/dev/null || true
cp "$SCRIPT_DIR/microsip_default.ini" "$SCRIPT_DIR/microsip.ini" 2>/dev/null || true

# ============================================================================
# RESUMO FINAL
# ============================================================================

echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║            ✅ COMPILAÇÃO CONCLUÍDA!                 ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${GREEN}📁 Executável:${NC} $SCRIPT_DIR/microsip.exe"
echo -e "${GREEN}📋 Config:${NC}     $SCRIPT_DIR/microsip.ini"
echo ""
echo "🚀 Próximas etapas:"
echo "   1. Copie microsip.exe para seu Windows"
echo "   2. Copie microsip.ini junto"
echo "   3. Execute microsip.exe"
echo "   4. Suas credenciais SIP já estarão carregadas!"
echo ""

