# 🔧 Compilar MicroSIP sem Docker

## ⚠️ Por que Docker não funciona para Windows em Linux?

Docker no Linux não consegue criar containers Windows. As imagens `windows/servercore` só funcionam em Docker for Windows.

---

## ✅ Soluções Alternativas

### **Opção 1: Usar VM Windows (RECOMENDADO)**

#### Requisitos:
- VirtualBox instalado
- Windows 10/11 VM
- Visual Studio 2022 Community

#### Passos:
```bash
# 1. No Linux, preparar os arquivos
cd /media/breno/Dados/Projetos/microsip
git add -A
git commit -m "MicroSIP com configurações pré-carregadas e URL oculta"
git push origin main

# 2. Na VM Windows, fazer clone
git clone <seu-repo>
cd microsip/MicroSIP-3.21.6-src

# 3. Abrir Visual Studio
# Arquivo → Abrir → Arquivo de Projeto
# Selecionar: microsip.vcxproj
# Build → Rebuild Solution
# Resultado: microsip.exe em: x64\Release\

# 4. Voltar ao Linux com o .exe
scp windows-user@windows-ip:path/to/microsip.exe ./
```

---

### **Opção 2: GitHub Actions (SEM MÁQUINA LOCAL)**

Usar GitHub Actions para compilar automaticamente no Windows:

```yaml
# .github/workflows/build-windows.yml
name: Build Windows

on: [push]

jobs:
  build:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v2
      - name: Setup MSBuild
        uses: microsoft/setup-msbuild@v1
      - name: Build
        run: msbuild MicroSIP-3.21.6-src/microsip.vcxproj /p:Configuration=Release /p:Platform=x64
      - name: Upload artifact
        uses: actions/upload-artifact@v2
        with:
          name: microsip.exe
          path: MicroSIP-3.21.6-src/x64/Release/microsip.exe
```

---

### **Opção 3: Wine Bottle (COMPLEXO)**

```bash
# Instalar Wine
sudo apt-get install wine wine32 wine64

# Tentar instalar Visual Studio via Wine (muito lento/complexo)
# Não recomendado para produção
```

---

## 📋 Status Atual

✅ Código modificado no Linux:
- ✅ Dados SIP pré-configurados
- ✅ URL da chamada recebida ocultada
- ✅ Todas as mudanças commitadas

❌ Compilação para Windows:
- ❌ Docker + Linux = Impossível (imagem Windows)
- ✅ VM Windows = Possível
- ✅ GitHub Actions = Possível
- ⚠️ Wine = Muito complexo

---

## 🎯 Recomendação

**Use VM Windows ou GitHub Actions** para compilar o código modificado.

Os arquivos estão prontos em `/media/breno/Dados/Projetos/microsip/`:
- `microsip_default.ini` ✅
- `MicroSIP-3.21.6-src/settings.cpp` ✅ (pré-config)
- `MicroSIP-3.21.6-src/mainDlg.cpp` ✅ (URL oculta)

