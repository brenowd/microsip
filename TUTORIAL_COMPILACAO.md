# 🚀 Passo-a-Passo: Compilar MicroSIP no Linux para Testar no Windows

## 📋 Pré-requisitos

### No Linux:
```bash
# Instalar Docker (melhor opção)
sudo apt-get update
sudo apt-get install docker.io docker-compose git

# Adicionar seu usuário ao grupo docker (sem sudo)
sudo usermod -aG docker $USER
newgrp docker
```

### No Windows (máquina de testes):
- Sistema operacional Windows 10/11
- Permissão para executar aplicativos

---

## 🔄 Workflow Recomendado

```
┌─────────────────────────────────────────┐
│ 1. EDITAR NO LINUX (VS Code)            │
│    • Modificar settings.cpp             │
│    • Editar microsip_default.ini        │
│    • Commit no Git                      │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 2. COMPILAR NO LINUX (Docker)           │
│    • ./build.sh docker                  │
│    • Gera: microsip.exe                 │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 3. TRANSFERIR para WINDOWS              │
│    • USB, Git, SSH, etc.                │
│    • Copiar microsip_default.ini também │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 4. TESTAR NO WINDOWS                    │
│    • Executar microsip.exe              │
│    • Verificar configurações             │
│    • Testar chamadas SIP                │
└─────────────────────────────────────────┘
```

---

## 🛠️ **PASSO 1: Editar Código no Linux**

### 1.1 Editar configurações padrão
```bash
cd /media/breno/Dados/Projetos/microsip

# Editar arquivo INI padrão
nano microsip_default.ini
```

**Campos importantes a customizar:**
```ini
[Account1]
label=Minha Conta
server=sip.seu-provider.com
username=seu_usuario
password=sua_senha
domain=seu-provider.com
displayName=Seu Nome
```

### 1.2 Configuração com variáveis de ambiente (opcional)
Ao invés de editar INI, pode-se usar variáveis:
```bash
export MICROSIP_ACCOUNT_SERVER="sip.seu-provider.com"
export MICROSIP_ACCOUNT_USERNAME="seu_usuario"
export MICROSIP_ACCOUNT_PASSWORD="sua_senha"
export MICROSIP_ACCOUNT_DOMAIN="seu-provider.com"
export MICROSIP_ACCOUNT_DISPLAYNAME="Seu Nome"

# Executar microsip.exe (no Windows) irá carregá-las
./microsip.exe
```

---

## 🐳 **PASSO 2: Compilar com Docker (RECOMENDADO)**

### 2.1 Preparar Docker
```bash
# Verificar se Docker está rodando
docker ps

# Se falhar, iniciar serviço (alguns Linux):
sudo systemctl start docker
```

### 2.2 Executar compilação
```bash
cd /media/breno/Dados/Projetos/microsip

# Compile (leva 15-30 min na primeira vez)
chmod +x build.sh
./build.sh docker
```

### 2.3 Resultado
```
✓ Build concluído!
Procure pelo .exe em: ./MicroSIP-3.21.6-src/Release/
```

**Arquivo gerado:**
```
MicroSIP-3.21.6-src/x64/Release/microsip.exe
```

---

## 💾 **PASSO 3: Transferir para Windows**

### Opção A: Via USB/Pen Drive
```bash
# No Linux, preparar arquivos
mkdir ~/microsip-build
cp MicroSIP-3.21.6-src/x64/Release/microsip.exe ~/microsip-build/
cp microsip_default.ini ~/microsip-build/

# Copiar para USB
cp -r ~/microsip-build /media/usb/
```

### Opção B: Via Git
```bash
# Fazer commit das modificações
cd /media/breno/Dados/Projetos/microsip
git add microsip_default.ini
git add MicroSIP-3.21.6-src/settings.cpp
git commit -m "Add pre-configuration support for SIP accounts"
git push

# No Windows, fazer clone/pull
git clone <seu-repo>
git pull origin main
```

### Opção C: Via SSH/SCP
```bash
# Do Linux, enviar para Windows (via SSH)
scp -r MicroSIP-3.21.6-src/x64/Release/microsip.exe user@windows-ip:C:\microsip\
scp microsip_default.ini user@windows-ip:C:\microsip\
```

---

## ✅ **PASSO 4: Testar no Windows**

### 4.1 Primeira execução
```bash
# CMD ou PowerShell no Windows
cd C:\microsip

# Executar com configuração padrão
microsip.exe

# Ou com variáveis de ambiente
set MICROSIP_ACCOUNT_SERVER=sip.seu-provider.com
set MICROSIP_ACCOUNT_USERNAME=seu_usuario
microsip.exe
```

### 4.2 Verificar se configurações foram carregadas
- Abrir microsip.exe
- Ir para: Settings → Accounts
- Verificar se Account 1 está preenchida
- Testar registração SIP

### 4.3 Se não aparecer configurado
```bash
# Verificar arquivo INI
C:\Users\[SEU_USER]\AppData\Roaming\MicroSIP\microsip.ini

# Ou (modo portable)
C:\microsip\microsip.ini
```

---

## 🔧 Troubleshooting

### ❌ Docker não compila
```bash
# Problema: Arquivo muito grande, timeout
# Solução: Aumentar timeout do Docker
docker build --no-cache -f Dockerfile.build -t microsip-builder --build-arg BUILDKIT_INLINE_CACHE=1 .

# Ou usar Wine local (menos recomendado)
./build.sh wine
```

### ❌ microsip.exe não inicia no Windows
```bash
# Possível motivo: DLLs faltando
# Solução 1: Instalar Visual C++ Redistributable
# https://support.microsoft.com/en-us/help/2977003

# Solução 2: Verificar dependências
dumpbin /dependents C:\microsip\microsip.exe
```

### ❌ Configurações não aparecem
```bash
# Verificar permissões de arquivo INI
# Confirmar que microsip_default.ini está no mesmo diretório do .exe

# Modo portable (recomendado para testes)
# Coloque microsip.exe e microsip_default.ini na mesma pasta
# Ao executar, criará config nessa pasta
```

### ❌ Senha não aparece depois de salvar
```bash
# Esperado! Senha é criptografada ao salvar
# Editar INI manualmente e adicionar senha em texto plano:
[Account1]
password=sua_senha

# Na próxima execução, será criptografada automaticamente
```

---

## 📊 Resultado Final

Após completar todos os passos, você terá:

✅ `microsip.exe` compilado do Linux  
✅ Configurações SIP pré-carregadas  
✅ Testado no Windows  
✅ Pronto para deployment  

---

## 🆘 Precisa de ajuda?

Se algo não funcionar:

1. Verificar logs do Docker:
```bash
docker logs <container_id>
```

2. Compilar localmente no Windows (fallback):
   - Instalar Visual Studio 2022 Community
   - Abrir microsip.vcxproj
   - Build → Rebuild Solution

3. Usar versão pré-compilada:
   - Download em: http://www.microsip.org

---

## 📝 Resumo dos Arquivos Criados

| Arquivo | Descrição |
|---------|-----------|
| `build.sh` | Script para compilar (Docker) |
| `Dockerfile.build` | Container para compilação |
| `microsip_default.ini` | Configurações padrão (customize!) |
| `MicroSIP-3.21.6-src/settings.cpp` | Modificado para suportar pré-config |

✅ **Tudo pronto para começar!**
