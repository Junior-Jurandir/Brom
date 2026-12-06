# 0007 · Resultados dos spikes do M0 (Web CORS, Secure Storage, Drift WASM e PDF)

- **Status:** Aceita
- **Data:** 2026-12-06

## Contexto

O roadmap ([04-roadmap.md](../produto/04-roadmap.md)) previu *spikes* de validação no marco **M0** para eliminar os quatro principais riscos técnicos de rodar o Brom 100% offline-first sem backend em **Android** e **Web**:

1. Política de CORS dos três provedores BYOK (Groq, Hugging Face Router e Anthropic) em chamadas diretas a partir do navegador.
2. Comportamento do `flutter_secure_storage` na Web.
3. Geração de PDF offline com fontes empacotadas e acentuação pt-BR.
4. Setup do Drift com SQLite WASM na Web e build Android completo.

## Resultados observados e decisões

### 1. CORS de provedores LLM na Web (`RNF-IA-005`)

Requisições reais `OPTIONS` (*preflight* CORS) enviadas com `Origin: http://localhost:8080`:

| Provedor | Endpoint testado | Status | Cabeçalhos observados | Decisão |
|---|---|---:|---|---|
| **Groq** | `https://api.groq.com/openai/v1/chat/completions` | `204 No Content` | `access-control-allow-origin: *`, `access-control-allow-headers: authorization,content-type` | Chamada direta do navegador suportada. |
| **Hugging Face** | `https://router.huggingface.co/v1/chat/completions` | `200 OK` | `Access-Control-Allow-Origin: *`, `Access-Control-Allow-Headers: authorization,content-type`, expõe `RateLimit` | Chamada direta do navegador suportada. |
| **Anthropic** | `https://api.anthropic.com/v1/messages` | `200 OK` | `access-control-allow-origin: *`, `access-control-allow-headers: x-api-key,anthropic-version,anthropic-dangerous-direct-browser-access,content-type` | Chamada direta suportada enviando o header `anthropic-dangerous-direct-browser-access: true` no cliente Web. |

### 2. `flutter_secure_storage` na Web (`flutter_secure_storage_web 2.1.1`)

- A inspeção do código do plugin confirmou que na Web ele criptografa cada valor com **WebCrypto `AES-GCM` (256 bits)** e IV aleatório de 12 bytes, salvando o texto cifrado e a chave JWK em `window.localStorage` (ou `sessionStorage`).
- Exige contexto seguro (`window.isSecureContext`: `HTTPS` ou `localhost`); fora dele lança `UnsupportedError`.
- **Decisão:** manter `SecureKeyStore` (`lib/data/secure/secure_key_store.dart`) usando `FlutterSecureStorage` e exibir no M6 aviso explícito ao usuário Web de que o isolamento no navegador é menor do que no Android Keystore.

### 3. PDF offline pt-BR (`pdf 3.13.1` + `printing 5.15.1`)

- O pacote `pdf` requer arquivos **TTF estáticos** (fontes variáveis não são suportadas). As 9 fontes estáticas (`Cinzel`, `Alegreya`, `Inter`) foram empacotadas em `assets/fonts/`.
- O teste `test/features/export/pdf_smoke_service_test.dart` validou geração offline sem `dart:io`, cabeçalho `%PDF-`, acentuação pt-BR completa e tempo abaixo do limite de 3 s (`RNF-PER-004`).

### 4. Drift WASM na Web e build Android (`drift 2.35.4`, `drift_flutter 0.3.1`, `sqlite3 3.9.2`)

- Os binários compatíveis com as versões resolvidas foram adicionados em `web/sqlite3.wasm` (`758.836` bytes, tag `sqlite3-3.9.2`) e `web/drift_worker.js` (`363.283` bytes, tag `drift-2.35.4`).
- `flutter build web --release` concluiu sem erros empacotando `sqlite3.wasm` e `drift_worker.js` em `build/web/`.
- `flutter build apk --debug` concluiu com sucesso (`build/app/outputs/flutter-apk/app-debug.apk`) com `minSdk = 24`, JDK 17 e NDK `28.2.13676358`.

### 5. Nota de compatibilidade do Flutter 3.50.2

- A versão instalada do Flutter (`3.50.2`, Dart `3.14.2`) depreca `package:flutter/material.dart` em favor de `package:material_ui/material_ui.dart` (`material_ui: ^1.1.0`). O projeto adota `package:material_ui/material_ui.dart` na camada de apresentação para manter `flutter analyze` com zero avisos.

## Consequências

- Os quatro riscos técnicos do M0 foram mitigados sem necessidade de backend ou proxy.
- Os comandos validados e versões de SDK passam a constar em [AGENTS.md](../../AGENTS.md).
