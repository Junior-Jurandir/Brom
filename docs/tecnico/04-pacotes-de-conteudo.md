# 04 · Pacotes de Conteúdo e Pipeline SRD 5.1

Este documento define o formato dos **pacotes de conteúdo** (`.brompack.json`), a organização das fontes no app (`RF-FON-*`) e o pipeline em `tool/content_pipeline/` que gera os assets do **SRD 5.1 em pt-BR**.

---

## 1. Tipos de fonte de conteúdo

| Tipo | `packId` | Origem | Editável? | Removível? |
|---|---|---|---|---|
| `builtIn` | `srd-5.1` | Embutido em `assets/content/srd-5.1/` | Não | Não (pode ser o único ativo) |
| `imported` | `<slug-do-pacote>` | Arquivo `.brompack.json` importado pelo usuário (`RF-FON-004`) | Não (somente atualização/substituição) | Sim (avisa se em uso, `RF-FON-006`) |
| `myContent` | `my-content` | Criado no app (`RF-FON-007`, `RF-MAG-010`, `RF-ITM-010`) | Sim | Não (entradas individuais são removíveis) |

### 1.1 Catálogo de fontes conhecidas (`RF-FON-003`)

A aba **Início / Fontes** exibe uma lista de fontes conhecidas da 5e 2014 (apenas metadados: nome, sigla e ano — **zero texto ou regra protegido embutido**) para orientar o jogador:

- `Livro do Jogador (PHB)` · `Guia do Mestre (DMG)` · `Manual dos Monstros (MM)` · `Guia de Xanathar para Todas as Coisas (XGE)` · `Caldeirão de Tasha de Tudo Mais (TCE)` · `Guia do Aventureiro para a Costa da Espada (SCAG)` · `Guia de Volo para Monstros (VGM)` · `Tomo de Inimigos de Mordenkainen (MTF)` · `Monstros do Multiverso (MPMM)` · `Tesouro dos Dragões de Fizban (FTD)`.

Se um pacote importado declarar `catalogId` correspondente, seu status muda de *Não disponível (importe um pacote)* para *Importada*.

---

## 2. Formato do pacote (`.brompack.json`)

Todo pacote é um JSON UTF-8 validado contra um schema versionado (`schemaVersion: 1`):

```jsonc
{
  "format": "brom.content_pack",
  "schemaVersion": 1,
  "id": "homebrew-mesa-sul",
  "name": "Conteúdo da Mesa do Sul",
  "version": "1.0.0",
  "rulesVersion": "srd-5.1",
  "catalogId": null,
  "authors": ["Jurandir"],
  "license": "Uso pessoal",
  "description": "Magias e itens criados para a campanha.",
  "languages": ["pt-BR"],
  "dependencies": [
    { "packId": "srd-5.1", "minVersion": "1.0.0" }
  ],
  "entries": {
    "spells": [
      {
        "id": "homebrew-mesa-sul:spell:shadow-blade-local",
        "type": "spell",
        "source": "homebrew-mesa-sul",
        "isCustom": true,
        "name": { "en": "Shadow Blade (Local)", "pt-BR": "Lâmina Sombria" },
        "level": 2,
        "school": "illusion",
        "castingTime": { "amount": 1, "unit": "bonusAction" },
        "range": { "type": "self" },
        "components": { "v": true, "s": true, "m": false },
        "duration": { "type": "timed", "amount": 1, "unit": "minute", "concentration": true },
        "ritual": false,
        "classes": ["srd-5.1:class:sorcerer", "srd-5.1:class:warlock", "srd-5.1:class:wizard"],
        "description": {
          "pt-BR": "Você tece fios de sombra para criar uma espada..."
        },
        "tags": ["Personalizada"]
      }
    ],
    "items": [
      {
        "id": "homebrew-mesa-sul:item:forge-ring",
        "type": "item",
        "source": "homebrew-mesa-sul",
        "isCustom": true,
        "name": { "en": "Ember Ring", "pt-BR": "Anel da Brasa" },
        "category": "ring",
        "rarity": "uncommon",
        "requiresAttunement": true,
        "weightLb": 0.0,
        "magicBonus": { "ac": 1 },
        "description": {
          "pt-BR": "Concede +1 na CA enquanto sintonizado."
        },
        "tags": ["Personalizado"]
      }
    ]
  }
}
```

### 2.1 Campos de `entries`

Um pacote pode conter qualquer subconjunto das chaves:
`races`, `subraces`, `classes`, `subclasses`, `features`, `backgrounds`, `feats`, `spells`, `items`, `monsters`, `conditions`, `rules`, `tables`.

---

## 3. Pipeline de geração do SRD 5.1 (`tool/content_pipeline/`)

### 3.1 Insumos reais em `referencias/`

| Origem | O que fornece | Regra de uso |
|---|---|---|
| `referencias/SRD_CC_v5.1.pdf` | Fonte de verdade mecânica: atributos, custos, pesos, círculo/escola/componentes de magia, tabelas de classe, blocos de estatísticas. | Licença CC-BY-4.0. |
| `referencias/decito-dnd5e-pt-br/compendium/` | Nomes e descrições traduzidas para **pt-BR** (formato Babele do Foundry VTT). | Usar **apenas** arquivos SRD 5.1 (sem `24`): `spells` (319), `items` (815), `tradegoods` (23), `classes` (12), `subclasses` (12), `classfeatures` (229), `races` (40), `backgrounds` (3), `monsters` (331), `monsterfeatures` (252), `rules` (20), `tables` (31). |
| `referencias/decito-dnd5e-pt-br/lang/pt-BR.json` | Rótulos padrão em pt-BR (perícias, atributos, condições, escolas). | Apoia consistência terminológica. |

> **Bloqueio obrigatório (`AGENTS.md`):** o pipeline **ignora explicitamente** todos os arquivos `*24.json` (`actors24`, `classes24`, `content24`, `equipment24`, `feats24`, `monsterfeatures24`, `origins24`, `spells24`, `tables24`).

### 3.2 Estágios do pipeline

A inspeção dos arquivos Babele mostrou que eles contêm apenas `name` e `description` (em HTML com marcações próprias do Foundry VTT), sem os campos numéricos estruturados (como círculo de magia, componentes, CA ou peso). Por isso, o pipeline combina uma base estruturada com a tradução:

```mermaid
flowchart LR
    SEED["1. Base estruturada SRD 5.1<br/>(tool/content_pipeline/seed/)"] --> MERGE["2. Mesclagem pt-BR<br/>(decito-dnd5e-pt-br)"]
    BABELE["referencias/decito-dnd5e-pt-br<br/>(sem arquivos *24.json)"] --> MERGE
    MERGE --> SAN["3. Sanitização HTML → Markdown<br/>(remove notas Foundry, limpa UUID/damage)"]
    SAN --> VAL["4. Validação + Ordenação<br/>determinística"]
    VAL --> OUT["assets/content/srd-5.1/*.json<br/>+ coverage_report.md"]
```

1. **Base estruturada (`tool/content_pipeline/seed/srd-5.1/`):** dados mecânicos extraídos e conferidos contra `SRD_CC_v5.1.pdf` (versionados no repositório sob CC-BY-4.0).
2. **Mesclagem de tradução:** associa cada entrada pelo nome canônico em inglês (`entries[enName]`), usando uma tabela de *aliases* para pequenas variações de grafia (ex.: pontuações ou parênteses).
3. **Sanitização de texto (HTML → Markdown restrito):**
   - Remover blocos inteiros `<section class="secret foundry-note" ...>...</section>`.
   - Converter `@UUID[...]{Texto exibido}` → `Texto exibido`.
   - Converter marcações de rolagem inline `[[/damage 2d6 acid]]{2d6}` e `[[/r ...]]` → `2d6` (texto limpo).
   - Converter HTML básico (`<p>`, `<strong>`, `<em>`, `<ul>`, `<ol>`, `<li>`, `<h3>`, `<table>`) em Markdown compatível com a UI; descartar qualquer tag `<script>`, `<style>` ou atributo `style`.
4. **Validação e saída determinística (`RNF-QLD-003`):**
   - Verifica que todo `ContentRef` interno existe no conjunto gerado (zero referências quebradas).
   - Ordena entradas e chaves JSON alfabeticamente para garantir saída reproduzível.
   - Gera `assets/content/srd-5.1/` (dividido por categoria: `manifest.json`, `spells.json`, `items.json`, `classes.json`, `races.json`, `backgrounds.json`, `monsters.json`, `rules.json`) e o relatório `tool/content_pipeline/coverage_report.md`.

### 3.3 Cobertura e fallback de idioma

- Se uma entrada do SRD não tiver tradução correspondente no Babele, o pipeline mantém `name["en"]` e registra o item no `coverage_report.md` para tradução incremental.
- Na UI, entradas sem tradução pt-BR exibem o texto em inglês com um selo discreto `"EN (sem tradução)"`.

---

## 4. Resolução de conflitos entre pacotes

- **Por ID:** nunca há colisão acidental entre pacotes distintos porque o `packId` faz parte do ID (`<packId>:<tipo>:<slug>`).
- **Por nome:** se dois pacotes ativos definirem entradas com o mesmo nome (ex.: uma magia personalizada com mesmo nome de uma magia do SRD), ambas aparecem na busca diferenciadas pelo `SourceBadge`.
- **Atualização de pacote:** importar um `.brompack.json` com o **mesmo `id`** pergunta ao usuário se deseja atualizar o pacote existente (mantendo referências dos personagens intactas).
- **Sobrescrita intencional (`overrides`):** fora da v1; registrar em ADR se for adicionada no futuro.

---

## 5. Validação na importação (`RF-FON-004`, `RNF-SEG-006`)

Ao importar um arquivo `.brompack.json` no app:

1. **Limite de tamanho:** rejeitar arquivos maiores que **10 MB**.
2. **Estrutura e versão:** validar JSON válido, `format == "brom.content_pack"`, `schemaVersion <= currentSupported`, `rulesVersion == "srd-5.1"`, e `id` reservado (`srd-5.1` e `my-content` não podem ser sobrescritos por importação).
3. **Sanitização:** remover qualquer HTML perigoso nas descrições antes de gravar no Drift.
4. **Integridade referencial:** checar dependências declaradas; se depender de outro pacote ausente, avisar antes de confirmar.
5. **Transação atômica:** gravar pacote + entradas + índice de busca normalizado em uma única transação do banco; em caso de falha, nada é persistido.
