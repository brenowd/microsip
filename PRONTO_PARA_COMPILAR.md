# ✅ Configuração SIP Concluída!

## 🎯 Dados Configurados:

```
Servidor: sip.fabricaderobo.com.br
Usuário: 133299002
Senha: gabi1234
Domínio: fabricaderobo.com.br
```

---

## 🚀 Próximos Passos:

### **1️⃣ Compilar o MicroSIP no Linux**

```bash
# Ir para o diretório do projeto
cd /media/breno/Dados/Projetos/microsip

# Dar permissão no script
chmod +x build.sh

# Compilar (usa Docker - levará 15-30 min na primeira vez)
./build.sh docker
```

Se Docker não tiver instalado ainda:
```bash
sudo apt-get update
sudo apt-get install docker.io docker-compose
sudo usermod -aG docker $USER
newgrp docker
```

---

### **2️⃣ Resultado da Compilação**

Após compilar, você terá:
```
MicroSIP-3.21.6-src/x64/Release/microsip.exe
```

---

### **3️⃣ Copiar para Windows**

Você precisa de dois arquivos:
1. ✅ `microsip.exe` (compilado)
2. ✅ `microsip_default.ini` (configuração)

**Opções para copiar:**
- USB/Pen Drive
- Git/GitHub
- SSH/SCP
- E-mail

---

### **4️⃣ Testar no Windows**

```batch
# Coloque os dois arquivos na mesma pasta, depois execute:
microsip.exe
```

**O que será carregado automaticamente:**
- ✅ Servidor SIP: `sip.fabricaderobo.com.br`
- ✅ Usuário: `133299002`
- ✅ Senha: `gabi1234`
- ✅ Domínio: `fabricaderobo.com.br`

A conta aparecerá já configurada em: **Settings → Accounts**

---

## 📝 Arquivos Modificados:

✅ `microsip_default.ini` - Dados SIP adicionados  
✅ `settings.cpp` - Suporte a pré-carregamento  

---

## ⚠️ Importante:

A **senha será criptografada automaticamente** quando o MicroSIP salvar as configurações.

---

## 💡 Alternativa: Variáveis de Ambiente

Se preferir não usar arquivo INI, no Windows você pode usar:

```batch
# No CMD antes de executar
set MICROSIP_ACCOUNT_SERVER=sip.fabricaderobo.com.br
set MICROSIP_ACCOUNT_USERNAME=133299002
set MICROSIP_ACCOUNT_PASSWORD=gabi1234
set MICROSIP_ACCOUNT_DOMAIN=fabricaderobo.com.br
set MICROSIP_ACCOUNT_DISPLAYNAME=133299002

microsip.exe
```

---

## 🎬 Resumo Visual:

```
┌─ LINUX (seu computador) ────────────────────┐
│                                             │
│  1. Dados já configurados em:              │
│     microsip_default.ini ✅                 │
│     settings.cpp ✅                         │
│                                             │
│  2. Compilar:                              │
│     ./build.sh docker                      │
│     ↓                                       │
│  3. Gera: microsip.exe ✅                   │
│                                             │
└─────────────────────────────────────────────┘
              ↓ (transferir via USB/Git)
┌─ WINDOWS (máquina de testes) ──────────────┐
│                                             │
│  microsip.exe + microsip_default.ini       │
│  ↓                                          │
│  Executar → Dados carregam automaticamente  │
│  ↓                                          │
│  Testa: sip.fabricaderobo.com.br ✅         │
│                                             │
└─────────────────────────────────────────────┘
```

---

**🚀 Está tudo pronto! Comece com: `./build.sh docker`**
