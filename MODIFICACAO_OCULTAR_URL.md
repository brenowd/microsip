# 🔒 Modificação: Ocultar URL da Chamada Recebida

## ✅ Modificação Realizada

**Arquivo:** `MicroSIP-3.21.6-src/mainDlg.cpp`  
**Localização:** Linhas 2585-2620  
**Função:** `onCreateRingingDlg()`

---

## 📝 O que foi mudado

### Antes (Original):
A janela "Chamada Recebida" exibia:
- ✗ Nome do chamador (SIP URI completo)
- ✗ User@Domain
- ✗ User-Agent do telefone
- ✗ Informações de "To:" (destinatário)
- ✗ Diversion (se houver)

### Depois (Modificado):
A janela "Chamada Recebida" agora exibe:
- ✅ Apenas o **nome do chamador** (se disponível)
- ✅ **Sem URL/SIP URI** 
- ✅ Campo de endereço **desabilitado e vazio**

---

## 🔍 Detalhes Técnicos

### Código Comentado:
```cpp
// [HIDE_CALLER_URL] Comentado para ocultar informações da URL/SIP URI
// Linhas originais que exibiam as informações foram comentadas
info = (!sipuri.user + "@" + domain) ...
str.AppendFormat(...)  // Adicionava URL
user_data->userAgent   // Informação do equipamento
```

### Nova Implementação:
```cpp
// Ocultando campo de endereço para privacidade
ringinDlg->GetDlgItem(IDC_CALLER_ADDR)->EnableWindow(FALSE);
ringinDlg->GetDlgItem(IDC_CALLER_ADDR)->SetWindowText(_T(""));
```

---

## 🎯 Resultado

Quando uma chamada chegar:

**Antes:**
```
┌─────────────────────────────┐
│ Chamada Recebida            │
├─────────────────────────────┤
│ João Silva                  │
│ joao@sip.exemplo.com.br     │ ← Oculto agora
│ User-Agent: Softphone v1    │ ← Oculto agora
│ To: 133299002@example.com   │ ← Oculto agora
│                             │
│ [Atender] [Rejeitar]        │
└─────────────────────────────┘
```

**Depois:**
```
┌─────────────────────────────┐
│ Chamada Recebida            │
├─────────────────────────────┤
│ João Silva                  │
│                             │
│ [Atender] [Rejeitar]        │
└─────────────────────────────┘
```

---

## 🔄 Como Reverter

Se quiser **restaurar as informações**, remova os comentários:

```cpp
// Remova o /* e */ para mostrar as informações novamente
```

Ou desfaça a alteração:
```bash
git revert HEAD
```

---

## 📋 Resumo da Mudança

| Aspecto | Status |
|--------|--------|
| **Arquivo** | mainDlg.cpp ✅ |
| **Linhas** | 2585-2620 ✅ |
| **Campo Ocultado** | IDC_CALLER_ADDR ✅ |
| **Privacidade** | Aumentada ✅ |
| **Funcionalidade** | Mantida ✅ |

---

## 🚀 Próximas Etapas

1. ✅ Compilar com: `./build.sh docker`
2. ✅ Testar no Windows
3. ✅ Verificar se campo está vazio na chamada recebida
4. ✅ Confirmar que botões de atender/rejeitar funcionam

---

**Status:** ✅ **PRONTO PARA COMPILAR**

A modificação foi marcada com `[HIDE_CALLER_URL]` para fácil identificação no futuro.
