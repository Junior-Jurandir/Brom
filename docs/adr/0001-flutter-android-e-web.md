# 0001 · Flutter multiplataforma com foco em Android e Web (PWA)

- **Status:** Aceita
- **Data:** 2026-12-05

## Contexto

O aplicativo será usado pessoalmente pelo autor e seu grupo de jogadores, que acessam principalmente pelo celular (**Android**) e pelo computador via **navegador (Web)** (`RNF-PLT-001`, `RNF-PLT-002`).

## Decisão

Desenvolver uma única base de código em **Flutter (Dart 3)** mirando **Android** (APK distribuído diretamente) e **Web** (site estático/PWA), com layout responsivo (`NavigationBar` no celular e `NavigationRail` + dois painéis em telas largas). iOS e builds desktop nativas ficam fora do escopo da v1.

## Alternativas consideradas

- **App nativo Android + app Web separado:** duplicaria todo o código de UI, ficha e integração com IA.
- **React Native / Expo:** ecossistema Web e geração de PDF offline com fontes embutidas menos uniformes que Flutter + pacote `pdf`.

## Consequências

- **Proibido** usar `dart:io` ou `dart:html` no código compartilhado; acesso a arquivos, compartilhamento e armazenamento específico de plataforma ficam atrás de *conditional imports* em `lib/core/platform/` (`AGENTS.md`, regra 7).
- O banco local (**Drift**) precisa funcionar tanto em SQLite nativo (Android) quanto em SQLite WASM/OPFS/IndexedDB (Web) — risco a validar no *spike* do **M0**.
- Todas as fontes tipográficas (`Cinzel`, `Alegreya`, `Inter`) serão empacotadas como assets para funcionar offline e na geração de PDF em ambas as plataformas.
