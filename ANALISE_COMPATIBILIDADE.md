# Análise de Compatibilidade MicroSIP - Windows vs Linux

## 📋 Resumo Executivo
O MicroSIP **NÃO roda nativamente em Linux** na versão atual. O código está compilado exclusivamente para Windows (Win32/x64) usando MFC (Microsoft Foundation Classes).

---

## 🔍 Análise Detalhada

### 1. **Arquitetura do Projeto**

| Aspecto | Windows | Linux |
|---------|---------|-------|
| **Compilador** | Visual C++ (MSVC) v140 | ❌ Não configurado |
| **Build System** | Visual Studio Project (.vcxproj) | ❌ Não existe |
| **Framework UI** | MFC (Microsoft Foundation Classes) | ❌ Não portável |
| **Arquivo de Configuração** | `microsip.ini` (INI format) | ✅ Compatível |

### 2. **Dependências do Windows**

#### **A. APIs Windows Específicas (Crítico)**
O código usa extensivamente APIs Windows que **não existem no Linux**:

```cpp
// settings.cpp - Gerenciamento de Registro
CRegKey regKey;
if (regKey.Open(HKEY_CURRENT_USER, rab, KEY_READ) == ERROR_SUCCESS) { ... }

// settings.cpp - Pastas especiais do Windows
SHGetSpecialFolderPath(0, ptr, CSIDL_APPDATA, FALSE);
SHGetSpecialFolderPath(0, ptr, CSIDL_LOCAL_APPDATA, FALSE);

// microsip.cpp - Detecção de Wine
HMODULE hntdll = GetModuleHandle(_T("ntdll.dll"));

// settings.cpp - Arquivo INI do Windows
GetPrivateProfileString(section, key, default, ptr, 256, iniFile);
WritePrivateProfileString(section, key, value, iniFile);

// global.cpp - Registry do Windows para inicialização
CRegKey regKey;
if (regKey.Create(HKEY_CURRENT_USER, rab) == ERROR_SUCCESS) { ... }
```

**Localizações encontradas:**
- `settings.cpp`: linhas 106, 115, 125-250
- `microsip.cpp`: linha 91
- `global.cpp`: linha 1631
- `SettingsDlg.cpp`: linha 381

#### **B. MFC (Microsoft Foundation Classes) - Interface**
Toda a UI é construída com MFC:
- `CDialog`, `CWnd`, `CListCtrl`
- `CString`, `CArray`, `CFile`
- Message Maps (`BEGIN_MESSAGE_MAP`)

MFC **não existe no Linux** e seria necessário reescrever toda a interface.

---

## 📊 Estrutura de Configurações SIP

### Localização das Configurações
```
Arquivo: microsip.ini
Local: 
  - Windows: %APPDATA%\MicroSIP\microsip.ini
  - Portable: exe_dir\microsip.ini
Formato: UTF-16 LE com BOM
```

### Estrutura de Dados de Conta

```cpp
struct Account {
    CString label;           // Nome da conta
    CString server;          // Servidor SIP
    CString proxy;           // Proxy SIP
    CString username;        // Usuário
    CString domain;          // Domínio
    int port;                // Porta
    CString authID;          // ID de Autenticação
    CString password;        // Senha (criptografada)
    CString displayName;     // Nome de exibição
    CString dialingPrefix;   // Prefixo de discagem
    CString dialPlan;        // Plano de discagem
    bool hideCID;           // Ocultar ID de chamada
    CString voicemailNumber; // Número da caixa postal
    CString srtp;           // SRTP (Secure RTP)
    CString transport;      // Transporte (TCP/UDP)
    CString publicAddr;     // Endereço Público
    int registerRefresh;    // Tempo de renovação
    int keepAlive;          // Keep Alive
    bool publish;           // Publicar status
    bool ice;               // ICE (NAT Traversal)
    bool allowRewrite;      // Permitir reescrita de endereço
    bool disableSessionTimer; // Desabilitar timer de sessão
};
```

### Seções do INI
```
[Settings]              # Configurações gerais
[Account1]              # Primeira conta SIP
[Account2]              # Segunda conta SIP
[AccountLocal]          # Conta local
[Calls]                 # Histórico de chamadas
[Dialed]                # Números discados
```

---

## 🔐 Criptografia de Senhas

Localização: `settings.cpp`, funções `IniDecrypt()` e `IniEncrypt()`

```cpp
CString IniEncrypt(CString str) {
    MFC::CCrypto crypto;
    CByteArray arPassword;
    CString key = (LPCTSTR)_GLOBAL_KEY;  // Chave definida em const.h
    if (!str.IsEmpty() && crypto.DeriveKey(key) && crypto.Encrypt(str, arPassword)) {
        res = MSIP::Bin2String(&arPassword);
    }
    return res;
}
```

**Importante:** Senhas são criptografadas usando chave em `const.h` (_GLOBAL_KEY)

---

## 🏗️ Modificações Necessárias para Pre-configuração

### Opção 1: Editar arquivo INI Manualmente
```ini
[Settings]
accountId=1
singleMode=1
enableLog=1

[Account1]
label=MyProvider
server=sip.provider.com
proxy=sip.provider.com:5060
username=seu_usuario
domain=provider.com
port=5060
displayName=Seu Nome
password=[CRIPTOGRAFADO]
authID=seu_usuario
transport=udp
keepAlive=180
publish=1
ice=1
srtp=0
registerRefresh=3600
```

### Opção 2: Pré-popular no Código Fonte
Modificar `settings.cpp` na função `AccountSettings::Init()` para adicionar valores padrão:

```cpp
// Após linha 817 em settings.cpp
if (firstRun && enableLocalAccount) {
    Account defaultAccount;
    defaultAccount.label = _T("MyProvider");
    defaultAccount.server = _T("sip.provider.com");
    defaultAccount.proxy = _T("sip.provider.com:5060");
    defaultAccount.username = _T("seu_usuario");
    defaultAccount.domain = _T("provider.com");
    defaultAccount.port = 5060;
    defaultAccount.transport = _T("udp");
    AccountSave(1, &defaultAccount);
}
```

---

## 🚫 Limitações para Linux

| Recurso | Status | Motivo |
|---------|--------|--------|
| **Build nativo** | ❌ Impossível | Usa MSVC + MFC |
| **Executável Linux** | ❌ Impossível | Código Windows-specific |
| **Wine/Proton** | ⚠️ Possível | Pode funcionar com Wine, mas requere DLLs |
| **Portabilidade** | ⚠️ Parcial | Núcleo PJSIP é cross-platform |
| **Config INI** | ✅ Portável | Arquivo é agnóstico |

---

## 💡 Alternativas para Linux

### 1. **Usar Wine/Proton**
```bash
wine microsip.exe
```
Requer instalação de dependências MFC, mas funcionaria para executar o binário Windows.

### 2. **Portar para Qt/GTK**
Reescrever UI usando Qt ou GTK (mantendo lógica PJSIP).

### 3. **Usar SIP Linux Alternatives**
- **Linphone** - Completo, multiplataforma
- **JAMI (GNU Ring)** - Comunicação distribuída
- **Baresip** - Minimalista
- **PJSUA-lib CLI** - Núcleo do MicroSIP, mas apenas linha de comando

---

## 📝 Recomendações para Pré-configuração

### Para compilação Windows com configurações pré-definidas:

**1. Criar arquivo de configuração padrão:**
```bash
# Criar microsip_default.ini com valores de produção
```

**2. Modificar Registry programaticamente:**
```cpp
// Em settings.cpp, adicionar suporte a arquivo .ini pré-carregado
bool LoadDefaultSettings() {
    if (fileExists("default_config.ini")) {
        CopyFile(_T("default_config.ini"), iniFile, FALSE);
        return true;
    }
    return false;
}
```

**3. Adicionar command-line arguments:**
```cpp
// Em microsip.cpp InitInstance()
CString cmdLineAccount = AfxGetApp()->m_lpCmdLine;
if (!cmdLineAccount.IsEmpty()) {
    // Carregar configuração específica
    accountSettings.AccountLoad(1, &accountSettings.account);
}
```

---

## 📦 Dependências Externas

### Usadas:
- **PJSIP** (SIP stack) - ✅ Cross-platform
- **JSON/jsoncpp** - ✅ Cross-platform
- **Crypto (MFC)** - ❌ Windows-only
- **HID (Human Interface Device)** - ⚠️ Platform-specific mas portável
- **langpack** - ✅ Cross-platform

---

## 🎯 Conclusão

**MicroSIP versão 3.21.6 é 100% Windows-only** no seu estado atual.

Para usar em Linux:
1. ✅ **Use Wine** para executar o binário Windows
2. ❌ **Não compile para Linux** sem reescrita substancial
3. ✅ **Use alternativas nativas** como Linphone ou JAMI
4. ✅ **Para pré-configuração**, edite o `microsip.ini` antes de executar

A lógica SIP (PJSIP) é portável, mas a UI e configurações do sistema são completamente Windows-dependent.

---

## 📞 Para Modificações de Código

Se deseja pre-popular as configurações SIP para compilação Windows, posso:
1. Modificar `settings.cpp` para aceitar arquivo de configuração padrão
2. Adicionar suporte a variáveis de ambiente para servidor SIP
3. Implementar wizard de configuração inicial customizável
4. Adicionar validação de configuração pré-carregada

**Qual seria sua preferência?**
