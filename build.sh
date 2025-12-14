#!/bin/bash
# Script para compilar MicroSIP no Linux usando Wine + Visual Studio Build Tools
# ou Docker com Windows Build Container

set -e

echo "=========================================="
echo "MicroSIP - Build Script (Linux → Windows)"
echo "=========================================="

BUILD_METHOD="${1:-docker}"
WORKSPACE="$(pwd)"

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Método de compilação: $BUILD_METHOD${NC}"

# ============================================
# MÉTODO 1: Docker (Recomendado)
# ============================================
if [ "$BUILD_METHOD" = "docker" ]; then
    echo -e "${GREEN}[1/3] Verificando Docker...${NC}"
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Docker não encontrado. Instale com: sudo apt-get install docker.io${NC}"
        exit 1
    fi

    echo -e "${GREEN}[2/3] Verificando Dockerfile...${NC}"
    if [ ! -f "Dockerfile.build" ]; then
        echo -e "${RED}Dockerfile.build não encontrado${NC}"
        exit 1
    fi

    echo -e "${GREEN}[3/3] Construindo imagem Docker e compilando...${NC}"
    docker build -f Dockerfile.build -t microsip-builder .
    docker run --rm -v "$WORKSPACE:/workspace" microsip-builder
    
    echo -e "${GREEN}✓ Build concluído!${NC}"
    echo -e "${YELLOW}Procure pelo .exe em: ./MicroSIP-3.21.6-src/Release/${NC}"

# ============================================
# MÉTODO 2: Wine Local
# ============================================
elif [ "$BUILD_METHOD" = "wine" ]; then
    echo -e "${YELLOW}Este método requer Visual Studio instalado via Wine${NC}"
    echo -e "${YELLOW}Não é recomendado. Use 'docker' em vez disso.${NC}"
    exit 1

# ============================================
# MÉTODO 3: Cross-compile com Clang-cl
# ============================================
elif [ "$BUILD_METHOD" = "clang" ]; then
    echo -e "${YELLOW}Tentando compilar com Clang-CL (experimental)...${NC}"
    if ! command -v clang-cl &> /dev/null; then
        echo -e "${RED}clang-cl não instalado. Instale com: sudo apt-get install clang${NC}"
        exit 1
    fi
    echo -e "${RED}MFC não suporta cross-compile com Clang. Use Docker.${NC}"
    exit 1
else
    echo -e "${RED}Método desconhecido: $BUILD_METHOD${NC}"
    echo "Opções: docker, wine, clang"
    exit 1
fi
