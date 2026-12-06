# 0002 · Regras D&D 5e SRD 5.1 embutidas e pacotes de conteúdo JSON

- **Status:** Aceita
- **Data:** 2026-12-05

## Contexto

O projeto precisa oferecer construtor de personagem, biblioteca de magias e lista de itens em pt-BR, respeitando direitos autorais. Os textos dos livros comerciais (Livro do Jogador, Xanathar, Tasha etc.) são protegidos; apenas o **SRD** possui licença aberta (CC-BY-4.0). Além disso, as regras 2014 (SRD 5.1) e 2024 (SRD 5.2) têm diferenças mecânicas relevantes, e o grupo do autor joga a edição 2014.

O repositório já conta em `referencias/` com `SRD_CC_v5.1.pdf` e o módulo de tradução pt-BR do Foundry VTT (`decito-dnd5e-pt-br`), que contém arquivos da edição 2014 e arquivos `24` (edição 2024).

## Decisão

1. Adotar exclusivamente as regras de **D&D 5e 2014 (SRD 5.1)** na v1.
2. Embutir no app apenas o conteúdo do **SRD 5.1**, gerado de forma reprodutível por `tool/content_pipeline/` combinando uma base mecânica estruturada (verificada contra `SRD_CC_v5.1.pdf`) com as traduções pt-BR de `referencias/decito-dnd5e-pt-br` — **excluindo explicitamente todos os arquivos `*24.json`**.
3. Suportar conteúdos adicionais e *homebrew* por meio de **pacotes importáveis** (`.brompack.json`) e da fonte local editável **"Meu Conteúdo"** (`RF-FON-*`).

## Alternativas consideradas

- **Suportar SRD 5.1 e 5.2 juntos desde o início:** dobraria a complexidade do construtor, do motor de regras e dos testes antes do primeiro marco jogável.
- **Embutir conteúdo de livros adicionais:** viola direitos autorais (regra de ouro 1 do `AGENTS.md`).

## Consequências

- Todo conteúdo tem `source` e `isCustom`, e referências usam o formato `<packId>:<tipo>:<slug>` derivado do nome em inglês.
- A aba Início lista fontes conhecidas apenas por metadados (sem texto protegido) e permite importar/ativar pacotes JSON.
- O pipeline em `tool/content_pipeline/` precisa sanitizar HTML do Foundry (`@UUID[...]`, `[[/damage ...]]`, `<section class="secret foundry-note">`) para Markdown limpo.
