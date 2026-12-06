# 07 · Convenções e Qualidade

Este documento define os padrões de código, testes, Git e automação de qualidade para humanos e agentes de IA.

---

## 1. Idioma e nomenclatura (`AGENTS.md`)

| Elemento | Idioma | Convenção | Exemplo |
|---|---|---|---|
| Código, símbolos, pacotes, arquivos | Inglês | `snake_case` (arquivos), `UpperCamelCase` (tipos), `lowerCamelCase` (membros) | `character_sheet_screen.dart`, `AbilityScoreTile`, `computeSheet` |
| Comentários de código | Inglês | Curtos; explicam o *porquê*, não o *o quê* | `// Errata: levels after 1st always grant at least 1 HP.` |
| Documentação (`docs/`) e prompts do Brom | Português (BR) | Termos do [glossário](../glossario.md) | `Salvaguarda`, `Círculo`, `Ígneo` |
| Textos de UI | Português (BR) | Sempre via `lib/l10n/app_pt.arb` | `l10n.characterArmorClassLabel` |
| Commits | Inglês | *Conventional Commits* | `feat(rules): add multiclass spell slot calculation` |

### 1.1 Sufixos padrão de classes

| Camada | Sufixo | Exemplo |
|---|---|---|
| Telas | `*Screen` | `CompendiumScreen` |
| Componentes visuais | `*Widget` / nome semântico | `AbilityScoreTile`, `SpellSlotTracker` |
| Controllers / Notifiers Riverpod | `*Controller` | `CharacterBuilderController` |
| Repositórios | `*Repository` | `CharacterRepository` |
| Serviços sem estado / externos | `*Service` / `*Provider` | `PdfExportService`, `GroqLlmProvider` |

---

## 2. Estilo Dart/Flutter e análise estática (`RNF-QLD-001`)

- Formatação obrigatória com `dart format` (largura padrão de 80 colunas).
- `analysis_options.yaml` na raiz (e herdado pelos pacotes) baseado em `package:flutter_lints/flutter.yaml` com regras adicionais recomendadas:
  - `prefer_const_constructors` / `prefer_const_declarations`
  - `always_declare_return_types`
  - `unawaited_futures`
  - `avoid_dynamic_calls`
  - `cancel_subscriptions` / `close_sinks`
  - `directives_ordering`
- **Zero warnings:** `flutter analyze` e `dart analyze` em `packages/*` devem passar limpos antes de qualquer merge.
- **Isolamento de plataforma:** nunca importar `dart:io` ou `dart:html` fora de `lib/core/platform/` (usar *conditional imports* para Android e Web).

---

## 3. Internacionalização (l10n)

- **Proibido** escrever strings literais visíveis ao usuário diretamente em widgets (`Text('Força')`).
- Todas as mensagens de UI ficam em `lib/l10n/app_pt.arb`, com chaves semânticas agrupadas por módulo (`common*`, `sources*`, `character*`, `compendium*`, `campaign*`, `brom*`, `settings*`) e descrição do contexto quando houver ambiguidade.
- Termos de jogo devem respeitar estritamente o [glossário](../glossario.md).

---

## 4. Estratégia de testes

```mermaid
flowchart TB
    E2E["Integração / Fluxos completos<br/>(criação nível 1, export→import, mesa Brom)"]
    WID["Widget tests<br/>(ficha, construtor, compêndio, mesa Brom)"]
    UNIT["Unitários (base da pirâmide)<br/>dnd_rules (≥90%) · content_model · brom_ai · pipeline"]
    UNIT --> WID --> E2E
```

| Alvo | Escopo e meta | Ferramentas |
|---|---|---|
| **`packages/dnd_rules`** | **≥ 90% de cobertura** (`RNF-QLD-002`). Todo teste cita a seção do `SRD_CC_v5.1.pdf`. | `dart test` |
| **`packages/content_model`** | Serialização *round-trip* (`toJson` → `fromJson`), validação e **migrações** de versões anteriores (`test/fixtures/schemas/`). | `dart test` |
| **`packages/brom_ai`** | Loop de turno, guardrails de tools, orçamento de contexto, protocolo JSON fallback, HTTP 429/401 com `FakeLlmProvider`. | `dart test` |
| **`tool/content_pipeline`** | Sanitização HTML→Markdown, rejeição de arquivos `*24.json`, determinismo de saída. | `dart test` |
| **App (`test/`)** | Widget tests das telas principais + smoke test de exportação/restauração de backup. | `flutter test`, `mocktail` |
| **Golden tests (opcional)** | Componentes críticos da ficha e renderização de páginas do PDF. | `matchesGoldenFile` |

---

## 5. Git, branches e commits

- **`main`** sempre compilando e com todos os testes verdes.
- Branches curtas por tarefa ou requisito: `feat/<escopo>`, `fix/<escopo>`, `docs/<escopo>`, `chore/<escopo>`.
- **Conventional Commits:**
  - `feat(scope): ...` — nova funcionalidade
  - `fix(scope): ...` — correção de bug
  - `docs(scope): ...` — documentação / ADR
  - `refactor(scope): ...` — refatoração sem mudança de comportamento
  - `test(scope): ...` — adição/ajuste de testes
  - `chore(scope): ...` — build, dependências, pipeline
  - Escopos sugeridos: `rules`, `content`, `pipeline`, `characters`, `compendium`, `campaigns`, `brom`, `export`, `ui`, `adr`.

---

## 6. CI sugerido (GitHub Actions)

Quando o código Flutter estiver no repositório (a partir do **M0**), configurar `.github/workflows/ci.yml` executando em todo *push* e *pull request*:

1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze` (app + pacotes)
3. `dart test` em `packages/content_model`, `packages/dnd_rules`, `packages/brom_ai` e `tool/content_pipeline`
4. `flutter test` (app)
5. `flutter build web --release` (garante compatibilidade Web/WASM)
6. `flutter build apk --debug` (garante build Android)

---

## 7. Checklist de conclusão (Definition of Done)

Alinhado ao `AGENTS.md`:

- [ ] Critérios de aceite dos `RF-*` envolvidos verificados.
- [ ] `flutter analyze` sem warnings e código formatado (`dart format`).
- [ ] Testes adicionados/atualizados e passando (obrigatórios no motor de regras).
- [ ] Validado em **Android** e **Web**.
- [ ] Textos novos em `lib/l10n/app_pt.arb`, seguindo o [glossário](../glossario.md).
- [ ] Sem vazamento de chaves de API ou conteúdo protegido não-SRD.
- [ ] Documentos ou ADRs atualizados se houve mudança de decisão ou schema.
