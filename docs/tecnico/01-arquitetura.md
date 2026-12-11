# 01 · Arquitetura

## 1. Visão geral

App Flutter **único** (Android + Web), **offline-first** (Drift SQLite/WASM) com sincronização bidirecional opcional na nuvem via **Supabase (Postgres + Auth + RLS)**. Lógica de domínio crítica isolada em **pacotes Dart puros**, testáveis sem Flutter e reutilizáveis pelo pipeline de conteúdo e pelo Brom.

```mermaid
flowchart TB
    subgraph App["Flutter App (lib/)"]
        UI["Presentation<br/>Widgets, Screens"]
        APP["Application<br/>Riverpod Controllers"]
        DATA["Data<br/>Repositories, Drift DB, Asset Loader, Secure Storage"]
    end

    subgraph Pkgs["Pacotes Dart puros (packages/)"]
        CM["content_model<br/>Modelos de conteúdo e personagem (freezed)"]
        RULES["dnd_rules<br/>Motor de regras SRD 5.1"]
        BROM["brom_ai<br/>Orquestrador, Provedores LLM, Tools, Contexto"]
    end

    subgraph Tool["tool/content_pipeline (CLI Dart)"]
        PIPE["Gera assets/content/srd-5.1"]
    end

    subgraph Ext["Externo"]
        LLM["Groq / Hugging Face / Anthropic"]
        REF["referencias/<br/>SRD PDF + tradução Babele"]
    end

    UI --> APP --> DATA
    APP --> RULES
    APP --> BROM
    DATA --> CM
    RULES --> CM
    BROM --> RULES
    BROM --> CM
    BROM -- HTTPS direto --> LLM
    PIPE --> CM
    REF --> PIPE
    PIPE -- JSON assets --> DATA
```

### Dependências permitidas

```
presentation → application → (data, dnd_rules, brom_ai) → content_model
brom_ai → dnd_rules → content_model
```

- `content_model` não depende de nada do projeto.
- `dnd_rules` e `brom_ai` **não** dependem de Flutter.
- Widgets não chamam repositórios diretamente: passam por providers da camada *application*.

## 2. Estrutura de pastas

```
brom/
├─ AGENTS.md
├─ README.md
├─ docs/
├─ referencias/                      # insumos (SRD PDF, tradução Babele)
├─ assets/
│  ├─ content/srd-5.1/               # GERADO pelo pipeline (não editar à mão)
│  ├─ fonts/
│  └─ images/
├─ lib/
│  ├─ main.dart
│  ├─ app/                           # MaterialApp, router, tema, bootstrap
│  │  ├─ router.dart
│  │  ├─ theme/
│  │  └─ bootstrap.dart
│  ├─ core/                          # utilidades transversais
│  │  ├─ platform/                   # abstrações (arquivos, share) com conditional imports
│  │  ├─ result.dart
│  │  └─ widgets/                    # componentes de design system
│  ├─ data/
│  │  ├─ db/                         # Drift: tabelas, DAOs, migrações (incl. sync_tombstones)
│  │  ├─ content/                    # carregamento de pacotes, índice de busca
│  │  ├─ sync/                       # Supabase Auth, backend PostgREST e sync bidirecional LWW
│  │  └─ secure/                     # chaves de API BYOK (nunca sincronizadas)
│  ├─ features/
│  │  ├─ auth/                       # conta Supabase (e-mail/senha) e status de sincronização
│  │  ├─ home/                       # painel + fontes de conteúdo
│  │  ├─ sources/
│  │  ├─ compendium/                 # magias e itens (leitura + personalizados)
│  │  ├─ characters/                 # lista, ficha, construtor, level up, inventário
│  │  ├─ campaigns/
│  │  ├─ brom/                       # telas da Mesa do Brom (usa packages/brom_ai)
│  │  ├─ export/                     # PDF, Markdown, JSON, backup
│  │  └─ settings/
│  │     (cada feature: presentation/ application/ data/ [domain/])
│  └─ l10n/                          # app_pt.arb
├─ packages/
│  ├─ content_model/
│  ├─ dnd_rules/
│  └─ brom_ai/
├─ tool/
│  └─ content_pipeline/
├─ test/                             # testes do app (widget, integração)
├─ android/
└─ web/
```

## 3. Stack

| Necessidade | Escolha | Observações |
|---|---|---|
| Estado / DI | **flutter_riverpod** + riverpod_generator | Providers por feature; `AsyncNotifier` para operações assíncronas. |
| Navegação | **go_router** | Deep links na Web; `StatefulShellRoute` para as abas. |
| Modelos imutáveis / JSON | **freezed** + **json_serializable** | Em `content_model` e onde houver modelos. |
| Banco local | **drift** + drift_flutter | SQLite nativo no Android; SQLite WASM na Web (exige `sqlite3.wasm` e worker em `web/`). |
| Armazenamento seguro | **flutter_secure_storage** | Chaves de API. Validar Web no spike M0. |
| HTTP / streaming | **http** | SSE para streaming das respostas LLM. Avaliar `dio` só se necessário. |
| PDF | **pdf** + **printing** | Funciona em Android e Web; fontes empacotadas. |
| Compartilhar / arquivos | **share_plus**, **file_picker** | Na Web, exportação = download. |
| IDs | **uuid** | v4 para entidades do usuário. |
| i18n | flutter_localizations + **intl** (ARB) | pt-BR. |
| Markdown na UI | a definir (ex.: `flutter_markdown_plus`) | O `flutter_markdown` original foi descontinuado. Avaliar no M1. |
| Lints | flutter_lints (+ regras extras) | Ver convenções. |
| Testes | flutter_test, test, mocktail | |

> Toda dependência nova deve suportar **Android e Web** e ser justificada (AGENTS.md).

## 4. Dados e persistência

Dois "mundos":

| Mundo | Origem | Armazenamento | Mutável? |
|---|---|---|---|
| **Conteúdo** (SRD, pacotes, Meu Conteúdo) | Assets JSON + arquivos importados + criação no app | Drift (tabelas de conteúdo + índice de busca normalizado) | SRD: não. Pacotes: substituíveis. Meu Conteúdo: sim. |
| **Dados do usuário** (personagens, campanhas, aventuras, preferências) | Usuário | Drift | Sim |

- **Personagens e aventuras** são guardados como **documento JSON** (mesmo schema da exportação) + colunas indexadas (nome, nível, classes, atualização). Isso deixa a exportação trivial e a evolução de schema mais simples.
- Na carga do app, o conteúdo das fontes ativas é indexado em memória (`ContentIndex`) para o motor de regras e as buscas (o volume do SRD é pequeno: centenas de entradas).
- Ver [modelo de dados](02-modelo-de-dados.md).

## 5. Motor de regras (`packages/dnd_rules`)

- API funcional: `CharacterSheet computeSheet(CharacterBuild build, ContentIndex content)`.
- Validações: `List<RuleIssue> validate(...)`, `Eligibility canLearnSpell(...)`, `MulticlassCheck canMulticlass(...)`.
- Ações de estado (para ficha e Brom): `applyDamage`, `heal`, `spendSlot`, `shortRest`, `longRest`, `addCondition`… retornam **novo** estado + evento (permite desfazer).
- Rolagem de dados: `DiceRoller` com RNG injetável (determinístico em testes).
- Especificação: [03-motor-de-regras-5e.md](03-motor-de-regras-5e.md).

## 6. Brom (`packages/brom_ai`)

```mermaid
flowchart LR
    UI[Mesa do Brom] --> ORC[Orchestrator]
    ORC --> CTX[ContextBuilder]
    ORC --> PROV{{LlmProvider}}
    PROV --> ANT[AnthropicProvider]
    PROV --> OAI[OpenAiCompatibleProvider<br/>Groq, HF Router]
    ORC --> TOOLS[ToolRegistry]
    TOOLS --> RULES[dnd_rules]
    TOOLS --> CONTENT[ContentIndex]
    ORC --> STORE[AdventureRepository]
    ORC --> MEM[MemoryManager<br/>resumos, crônica, entidades]
```

Detalhes em [06-brom-mestre-ia.md](06-brom-mestre-ia.md).

## 7. Plataforma: Android × Web

| Tema | Android | Web |
|---|---|---|
| Banco | SQLite nativo | SQLite WASM (OPFS/IndexedDB) |
| Arquivos (exportar) | `share_plus` | Download via navegador |
| Arquivos (importar) | `file_picker` | `file_picker` (input file) |
| Chaves | Keystore | WebCrypto + localStorage (proteção menor, avisar usuário) |
| Chamadas LLM | Diretas | Diretas, **dependem de CORS do provedor** (Anthropic exige header `anthropic-dangerous-direct-browser-access: true`) |
| Offline | Nativo | PWA + service worker |

Código específico de plataforma fica em `lib/core/platform/` com *conditional imports* (`if (dart.library.js_interop)`).

## 8. Tratamento de erros

- Camadas de dados retornam `Result<T, AppFailure>` (ou lançam exceções tipadas capturadas no controller), nunca exceções genéricas para a UI.
- Falhas de IA têm tipos próprios: `RateLimited`, `InvalidKey`, `ProviderUnavailable`, `ContextTooLong`, `MalformedResponse`.
- Logs locais (debug) sem dados sensíveis.

## 9. Riscos técnicos e mitigação

| Risco | Mitigação |
|---|---|
| CORS bloquear chamadas LLM na Web (Groq/HF) | Spike no M0; se bloqueado, Brom funciona só no Android para aquele provedor, ou usamos outro provedor/endpoint compatível. Registrar em ADR. |
| Limites dos planos gratuitos (tokens/min) | Orçamento de contexto enxuto, resumos, backoff, troca de modelo. |
| Modelos gratuitos com *tool calling* fraco | Protocolo JSON alternativo + validação e reparo de respostas. |
| Dados apagados na Web (limpeza do navegador) | Backup por arquivo + lembretes. |
| Lacunas na tradução pt-BR | Relatório do pipeline; *fallback* para o texto em inglês com selo "sem tradução". |
| Drift WASM com complexidade de setup | Spike no M0; alternativa: `sembast` (IndexedDB) para Web. |
