# 🔨 Como Compilar MicroSIP no Linux para Rodar no Windows

**Situação**: Você tem apenas um Celeron no Windows e precisa compilar no Linux.

**Solução**: Usar **GitHub Actions** (cloud) para compilação automática.

---

## ✅ OPÇÃO 1: GitHub Actions (RECOMENDADO - Mais Fácil)

### 🎯 Vantagens:
- ✅ Compila na nuvem (sem recursos do seu PC)
- ✅ Automático a cada push
- ✅ Resultados prontos para download
- ✅ 100% compatível com Windows

### 📋 Passo a Passo:

#### 1️⃣ Fazer Push para GitHub

```bash
cd /media/breno/Dados/Projetos/microsip

# Inicializar Git (se não tiver)
git init
git config user.email "seu-email@gmail.com"
git config user.name "Seu Nome"

# Adicionar todos os arquivos
git add -A

# Fazer commit
git commit -m "MicroSIP com SIP pré-configurado e URL oculta"

# Crie um repositório VAZIO em github.com/seu-usuario/microsip
# Depois execute:

git remote add origin https://github.com/seu-usuario/microsip.git
git branch -M main
git push -u origin main
```

#### 2️⃣ Ativar GitHub Actions

- Abra seu repositório em github.com
- Clique em **Settings** → **Actions** → **General**
- Marque: **"Allow all actions and reusable workflows"**
- Salve

#### 3️⃣ Compilar Automaticamente

```bash
# Opção A: Fazer push (ativa compilação automática)
git add -A
git commit -m "Novo build"
git push

# Opção B: Disparar manualmente
# Vá em: Actions → "🔨 Compilar MicroSIP para Windows" → "Run workflow"
```

#### 4️⃣ Baixar Resultado

- Vá em: **Actions** → Último workflow
- Clique em **Run summary**
- Procure por **"microsip-windows"** em "Artifacts"
- Clique para download

#### 5️⃣ Executar no Windows

```cmd
# No seu Windows (Celeron):
1. Copie microsip.exe e microsip.ini para uma pasta
2. Execute microsip.exe
3. Pronto! Suas credenciais SIP já estarão carregadas
```

---

## ⚠️ OPÇÃO 2: Compilar Localmente no Linux com Wine

Se você preferir compilar **localmente** no Linux (mais demorado):

### Requisitos:
```bash
# Instalar Wine (já tem!)
sudo apt-get install wine wine32 wine64 winetricks

# Instalar Visual Studio Build Tools via Wine
# Download: https://visualstudio.microsoft.com/visual-cpp-build-tools/
# Salve como: vs_BuildTools.exe
```

### Compilar:

```bash
cd /media/breno/Dados/Projetos/microsip

# Tornar script executável
chmod +x compile-wine.sh

# Executar
./compile-wine.sh
```

### ⏱️ Tempo esperado:
- Primeira vez: 30-60 minutos
- Próximas vezes: 5-15 minutos

### 📁 Resultado:
- `microsip.exe` será salvo em `/media/breno/Dados/Projetos/microsip/`

---

## 🚨 OPÇÃO 3: Usar Wine + Instalador Offline (Complexo)

Se a internet for lenta, pode usar instalador offline do Visual Studio:

```bash
# Baixar offline (arquivo gigante ~15GB)
# https://docs.microsoft.com/en-us/visualstudio/install/create-an-offline-installation-of-visual-studio

# Depois:
chmod +x compile-wine.sh
./compile-wine.sh
```

---

## ✅ VERIFICAÇÃO FINAL

Depois de qualquer método, você terá:

```
microsip.exe ← Executável compilado para Windows
microsip.ini ← Configuração SIP pré-carregada
```

### Testar no Windows (Celeron):

```cmd
# Abrir Prompt de Comando
cd pasta\do\microsip
microsip.exe

# Verificar:
✅ Abre a janela do MicroSIP
✅ Já tem a conta SIP 133299002 carregada
✅ Ao receber chamada: mostra só o nome, SEM URL
```

---

## 🆘 Troubleshooting

### "GitHub não compila"
- ✅ Verifique se o repositório é **público**
- ✅ Verifique se `.github/workflows/build-windows.yml` existe
- ✅ Clique em **Actions** → habilite workflows

### "microsip.exe não funciona no Windows"
- ✅ Certifique-se de copiar também o `microsip.ini`
- ✅ Verifique se é a versão Win32 (não x64)
- ✅ Instale Visual C++ Redistributable no Windows

### "Wine muito lento"
- ✅ Use GitHub Actions (solução recomendada)
- ✅ Ou aguarde a compilação (~1-2 horas)

---

## 📊 Resumo Comparativo

| Método | Tempo | Dificuldade | Local | Recomendado |
|--------|-------|-------------|-------|------------|
| GitHub Actions | 5-10 min | Fácil | Cloud | ✅ **SIM** |
| Wine Local | 30-60 min | Médio | Linux | ⚠️ Alternativa |
| Wine Offline | 60+ min | Difícil | Linux | ❌ Não |

---

## 🎯 Resultado Final

Você terá um `microsip.exe` que:

✅ Roda no Windows (mesmo em Celeron)
✅ Já tem SIP 133299002 configurado
✅ Oculta URL nas chamadas recebidas
✅ Pronto para usar!

