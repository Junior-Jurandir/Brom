# AGENTS.md: Regras para agentes de IA no projeto Brom

Este arquivo orienta qualquer agente de IA (ou humano) que for escrever código neste repositório. **Leia por inteiro antes de começar uma tarefa.**

---

## 1. O que é o projeto

App Flutter (**Android + Web**) para jogadores de **D&D 5e usando exclusivamente as regras do SRD 5.1**, com construtor de personagem, compêndio de magias/itens em pt-BR, campanhas e um **Mestre de RPG com IA chamado Brom**. Uso pessoal, **offline-first, sem servidor**, e cada usuário fornece sua própria chave de API de IA.

Documentação completa: [README.md](README.md) → `docs/`.

## 2. Onde está cada coisa

| Precisa de… | Leia |
|---|---|
| O que construir e critérios de aceite | `docs/produto/02-requisitos-funcionais.md` (IDs `RF-*`) |
| Restrições de qualidade/plataforma | `docs/produto/03-requisitos-nao-funcionais.md` (IDs `RNF-*`) |
| Em que ordem construir | `docs/produto/04-roadmap.md` |
| Telas, navegação e fluxos | `docs/ux/` |
| Estrutura de pastas, camadas, pacotes | `docs/tecnico/01-arquitetura.md` |
| Entidades, IDs, banco | `docs/tecnico/02-modelo-de-dados.md` |
| Fórmulas e regras do jogo | `docs/tecnico/03-motor-de-regras-5e.md` |
| Formato do conteúdo SRD / pacotes | `docs/tecnico/04-pacotes-de-conteudo.md` |
| JSON/MD/PDF de personagem | `docs/tecnico/05-exportacao-importacao.md` |
| Mestre IA (Brom) | `docs/tecnico/06-brom-mestre-ia.md` |
| Estilo de código, testes, commits | `docs/tecnico/07-convencoes-e-qualidade.md` |
| Por que algo foi decidido | `docs/adr/` |
| Termos de jogo em pt-BR | `docs/glossario.md` |

## 3. Regras de ouro (não negociáveis)

1. **Somente SRD 5.1.** Nunca embuta no app texto de livros protegidos (PHB, Xanathar, Tasha etc.), nem de regras 2024. Conteúdo oficial entra **apenas** pelo pipeline em `tool/content_pipeline/`, a partir do SRD 5.1 + tradução `referencias/decito-dnd5e-pt-br` (arquivos **sem** sufixo `24`).
2. **Motor de regras é Dart puro.** `packages/dnd_rules` não importa Flutter, não faz I/O e é 100% determinístico (RNG injetável). Toda regra nova vem com teste unitário citando a seção do SRD.
3. **Valores derivados não são persistidos.** Persistimos *escolhas* (raça, classes, atributos base, opções) e *estado* (PV atuais, espaços gastos, inventário). CA, modificadores, bônus etc. são sempre recalculados pelo motor.
4. **A IA narra; o app decide.** O Brom nunca inventa resultados de dados nem altera a ficha diretamente. Toda rolagem, dano, cura, gasto de recurso ou item passa por uma *tool* determinística executada pelo app.
5. **Chaves de API são sagradas.** Armazene chaves de provedores de IA (BYOK) somente via `flutter_secure_storage`, nunca em `AppSettings` nem no Supabase. Nunca logue, nunca envie a terceiros além do provedor escolhido, nunca comite chaves secretas (inclusive `SUPABASE_SECRET_KEY`).
6. **Offline-first com sync opcional em nuvem.** Nenhuma funcionalidade de jogo pode exigir servidor próprio ou login obrigatório; o app funciona 100% offline no Drift e sincroniza bidirecionalmente com Supabase Postgres (Auth + RLS estrita) quando o usuário optar por entrar. Rede só é usada para chamadas ao provedor de IA (BYOK) e sync opcional com Supabase.
7. **Android e Web sempre.** Código compartilhado não pode usar `dart:io` diretamente; use abstrações com *conditional imports*. Teste nas duas plataformas antes de concluir uma feature.
8. **Schemas versionados.** Mudou o formato de personagem, pacote ou aventura? Incremente `schemaVersion`, escreva a migração e o teste, e atualize o documento técnico correspondente.
9. **Glossário manda.** Textos de UI e prompts em pt-BR usam os termos de `docs/glossario.md` (ex.: *Salvaguarda*, *Círculo* de magia, dano *Ígneo*).
10. **Docs vivas.** Se uma decisão mudar, atualize o documento e crie/atualize um ADR no mesmo commit.

## 4. Idiomas

- **Código, identificadores, nomes de arquivos, commits:** inglês.
- **Comentários de código:** inglês (curtos; explique o *porquê*).
- **Documentação (`docs/`), textos de UI, prompts do Brom:** português do Brasil.
- Textos de UI **sempre** via arquivos ARB (`lib/l10n/`), nunca strings literais em widgets.

## 5. Stack (resumo, detalhes em `docs/tecnico/01-arquitetura.md`)

Flutter 3.50.2 (stable) · Dart 3.14.2 · `material_ui` (`package:material_ui/material_ui.dart` — `package:flutter/material.dart` foi deprecado nesta versão) · Riverpod (com codegen) · go_router · freezed + json_serializable · Drift (SQLite; WASM na Web) · Supabase (`supabase_flutter`: Postgres + Auth + RLS) · flutter_secure_storage · pdf + printing · share_plus · file_picker · http (com streaming SSE).

Novas dependências exigem justificativa no PR e verificação de suporte a **Android e Web**.

## 6. Comandos

> Confirmados no marco M0 com **Flutter 3.50.2** (Dart 3.14.2) e JDK 17.

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build                                # codegen (freezed, riverpod, drift)
dart format --output=none --set-exit-if-changed lib test packages tool
flutter analyze                                            # deve passar sem warnings
flutter test                                               # app
(cd packages/content_model && dart test)                   # modelos
(cd packages/dnd_rules && dart test)                       # motor de regras
(cd packages/brom_ai && dart test)                         # mestre IA
dart run tool/content_pipeline/bin/build.dart              # regenera assets/content/srd-5.1
flutter build web --release                                # build Web + WASM
flutter build apk --debug                                  # build Android
flutter run -d chrome                                      # Web
flutter run -d <android-id>                                # Android
```

## 7. Definição de pronto (DoD)

Uma tarefa só está pronta quando:

- [ ] Atende aos critérios de aceite dos `RF-*` envolvidos.
- [ ] `flutter analyze` sem warnings; código formatado (`dart format`).
- [ ] Testes adicionados/atualizados e passando (motor de regras: obrigatórios).
- [ ] Funciona em Android **e** Web.
- [ ] Textos novos estão nos ARB, com termos do glossário.
- [ ] Docs/ADRs atualizados se houve mudança de decisão ou formato.

## 8. O que NÃO fazer

- ❌ Copiar texto de livros oficiais protegidos, nem "de memória".
- ❌ Usar dados `*24.json` (regras 2024) da pasta de tradução.
- ❌ Colocar lógica de regra em widgets ou controllers. Ela vai para `packages/dnd_rules`.
- ❌ Fazer o LLM calcular CA, bônus, dano ou resultado de dado.
- ❌ Adicionar backend próprio customizado, analytics ou telemetria, ou expor `SUPABASE_SECRET_KEY` no cliente.
- ❌ Hardcodar tabelas de classe no código quando elas existem nos dados de conteúdo (o motor lê progressões dos pacotes).
