# 02 · Modelo de Dados

## 1. Princípios

1. **Escolhas, não resultados:** o personagem guarda o que o jogador escolheu; o motor calcula o resto.
2. **IDs estáveis e legíveis** para conteúdo: `<packId>:<tipo>:<slug>`, com o slug derivado do **nome em inglês** (estável entre traduções).
   - Ex.: `srd-5.1:spell:fireball`, `srd-5.1:class:wizard`, `srd-5.1:subrace:high-elf`, `my-content:item:lamina-do-ferreiro`.
3. **UUID v4** para entidades do usuário (personagens, campanhas, aventuras, sessões).
4. **Textos localizados** em mapas por idioma: `{ "pt-BR": "...", "en": "..." }`.
5. **Unidades canônicas do SRD** (pés e libras) nos dados numéricos; conversão para metros/kg só na exibição.
6. Todo conteúdo tem `source` (pack) e `isCustom`.

## 2. Diagrama de entidades

```mermaid
erDiagram
    CONTENT_PACK ||--o{ CONTENT_ENTRY : contem
    CONTENT_ENTRY ||--|| RACE : "tipo"
    CONTENT_ENTRY ||--|| CLASS : "tipo"
    CONTENT_ENTRY ||--|| SPELL : "tipo"
    CONTENT_ENTRY ||--|| ITEM : "tipo"
    RACE ||--o{ SUBRACE : possui
    CLASS ||--o{ SUBCLASS : possui
    CLASS ||--o{ FEATURE : "concede por nível"
    SUBCLASS ||--o{ FEATURE : "concede por nível"

    CHARACTER ||--|{ CLASS_LEVEL : "tem"
    CHARACTER }o--|| RACE : usa
    CHARACTER }o--|| BACKGROUND : usa
    CHARACTER ||--o{ CHOICE : "registra"
    CHARACTER ||--o{ KNOWN_SPELL : conhece
    CHARACTER ||--o{ INVENTORY_ENTRY : carrega
    KNOWN_SPELL }o--|| SPELL : referencia
    INVENTORY_ENTRY }o--|| ITEM : referencia

    CAMPAIGN }o--o{ CHARACTER : vincula
    CAMPAIGN ||--o{ SESSION_LOG : registra
    CAMPAIGN ||--o{ CAMPAIGN_NOTE : "PNJs, locais, missões"

    ADVENTURE }o--|| CHARACTER : "jogada com"
    ADVENTURE }o--o| CAMPAIGN : "parte de"
    ADVENTURE ||--o{ TURN : registra
    ADVENTURE ||--o{ MEMORY_ENTRY : lembra
```

## 3. Conteúdo

### 3.1 Base comum

```dart
// packages/content_model (pseudocódigo freezed)
class ContentRef { String id; }              // "srd-5.1:spell:fireball"

abstract class ContentEntry {
  String id;
  String type;            // race | subrace | class | subclass | background | feat | spell | item | feature | condition | monster | rule
  String source;          // packId
  bool isCustom;
  LocalizedText name;     // {"en": "Fireball", "pt-BR": "Bola de Fogo"}
  LocalizedText? description; // Markdown restrito
  List<String> tags;
}
```

### 3.2 Magia

| Campo | Tipo | Exemplo |
|---|---|---|
| `level` | int 0–9 | `3` |
| `school` | enum | `evocation` |
| `castingTime` | `{amount, unit, reactionTrigger?}` | `{1, action}` |
| `range` | `{type: self/touch/ranged/sight/unlimited/special, distanceFt?}` | `{ranged, 150}` |
| `area` | `{shape, sizeFt}?` | `{sphere, 20}` |
| `components` | `{v, s, m, material?, materialCostGp?, consumed?}` | `{true,true,true,"uma pequena bola de guano de morcego e enxofre"}` |
| `duration` | `{type: instant/timed/untilDispelled/special, amount?, unit?, concentration}` | `{instant}` |
| `ritual` | bool | `false` |
| `classes` | `List<ContentRef>` | `[sorcerer, wizard]` |
| `higherLevels` | LocalizedText? | "Em Círculos Superiores…" |
| `damage` | `{dice, type, scaling}?` | opcional (auxilia Brom/rolador) |
| `save` | `{ability}?` | `{dex}` |
| `attackType` | `melee/ranged/null` | |

### 3.3 Item

| Campo | Tipo | Observação |
|---|---|---|
| `category` | enum: `weapon, armor, shield, gear, tool, mount, vehicle, tradeGood, ammunition, focus, pack, wondrous, potion, ring, rod, scroll, staff, wand` | |
| `costCp` | int? | Custo canônico em peças de cobre |
| `weightLb` | double? | |
| `rarity` | enum? | `common…artifact` (itens mágicos) |
| `requiresAttunement` | `bool` + `attunementRequirement?` | ex.: "por um mago" |
| `weapon` | `{category: simple/martial, kind: melee/ranged, damage: {dice, type}, versatileDice?, properties[], rangeFt?: {normal, long}}` | |
| `armor` | `{type: light/medium/heavy/shield, baseAc, dexCap?, strengthReq?, stealthDisadvantage}` | |
| `magicBonus` | `{attack?, damage?, ac?, saves?}` | Para itens +1/+2/+3 e personalizados |
| `packContents` | `List<{ref, qty}>` | Pacotes de equipamento |

### 3.4 Raça / Sub-raça, Classe / Subclasse, Antecedente, Talento

Modelados com **progressões declarativas** (inspiradas no sistema de *advancement* do Foundry):

```jsonc
// classe (trecho)
{
  "id": "srd-5.1:class:wizard",
  "hitDie": 6,
  "primaryAbilities": ["int"],
  "savingThrows": ["int", "wis"],
  "multiclass": { "prerequisites": [{"int": 13}], "proficiencies": [] },
  "spellcasting": {
    "ability": "int",
    "progression": "full",          // full | half | pact | none
    "preparation": "prepared",      // known | prepared | spellbook
    "preparedFormula": "abilityMod + classLevel",
    "cantripsKnown": [3,3,3,4,4,4,4,4,4,5,5,5,5,5,5,5,5,5,5,5],
    "spellList": "srd-5.1:spelllist:wizard"
  },
  "subclassLevel": 2,
  "advancements": [
    { "level": 1, "type": "proficiencies", "grants": ["weapon:dagger", "weapon:dart", "weapon:sling", "weapon:quarterstaff", "weapon:light-crossbow"] },
    { "level": 1, "type": "skillChoice", "choose": 2, "from": ["arcana","history","insight","investigation","medicine","religion"] },
    { "level": 1, "type": "feature", "ref": "srd-5.1:feature:arcane-recovery" },
    { "level": 4, "type": "abilityScoreImprovement" },
    { "level": 2, "type": "subclass" }
  ]
}
```

Tipos de *advancement* previstos: `feature`, `proficiencies`, `skillChoice`, `toolChoice`, `languageChoice`, `expertise`, `abilityScoreImprovement`, `abilityBonus` (raças), `abilityBonusChoice`, `subclass`, `fightingStyle`, `scaleValue` (ex.: dado de Ataque Furtivo, dano de Fúria, dado de Artes Marciais), `resource` (ex.: usos de Fúria), `spellGrant` (magias sempre preparadas), `hitPoints`, `size`, `speed`, `senses` (visão no escuro), `resistance`.

### 3.5 Características (features)

```jsonc
{
  "id": "srd-5.1:feature:unarmored-defense-barbarian",
  "type": "feature",
  "name": {"en": "Unarmored Defense", "pt-BR": "Defesa sem Armadura"},
  "description": {"pt-BR": "..."},
  "effects": [ { "kind": "acFormula", "formula": "10 + dex + con", "when": "noArmor", "allowShield": true } ],
  "uses": null
}
```

Efeitos automatizados suportados (v1): `acFormula`, `acBonus`, `speedBonus`, `proficiency`, `expertise`, `resistance`, `savingThrowBonus`, `attackBonus`, `damageBonus`, `hpPerLevel` (ex.: Anão da Colina), `sense`. Características **sem** efeitos são apenas texto (válido e esperado).

## 4. Personagem

Documento `CharacterDocument` (é exatamente o que vai no JSON exportado; ver [exportação](05-exportacao-importacao.md)):

```jsonc
{
  "id": "6f1c…",
  "name": "Elara Vento-Prata",
  "rules": "srd-5.1",
  "freeMode": false,
  "race": { "ref": "srd-5.1:race:elf", "subrace": "srd-5.1:subrace:high-elf" },
  "background": { "ref": "srd-5.1:background:acolyte" },
  "abilityScores": {
    "method": "pointBuy",
    "base": { "str": 8, "dex": 14, "con": 13, "int": 15, "wis": 12, "cha": 10 }
  },
  "levels": [   // ordem importa (1º nível define proficiências iniciais)
    { "class": "srd-5.1:class:wizard", "hp": { "method": "max" } },
    { "class": "srd-5.1:class:wizard", "hp": { "method": "average" } },
    { "class": "srd-5.1:class:wizard", "hp": { "method": "roll", "value": 5 } }
  ],
  "subclasses": { "srd-5.1:class:wizard": "srd-5.1:subclass:school-of-evocation" },
  "choices": [
    { "origin": "srd-5.1:class:wizard@1", "key": "skillChoice", "values": ["arcana", "history"] },
    { "origin": "srd-5.1:subrace:high-elf", "key": "cantrip", "values": ["srd-5.1:spell:fire-bolt"] },
    { "origin": "srd-5.1:class:wizard@4", "key": "abilityScoreImprovement", "values": ["int", "int"] }
  ],
  "spells": [
    { "ref": "srd-5.1:spell:magic-missile", "class": "srd-5.1:class:wizard", "status": "spellbook", "prepared": true }
  ],
  "inventory": [
    { "id": "a1…", "ref": "srd-5.1:item:dagger", "qty": 1, "equipped": true, "attuned": false, "notes": "" }
  ],
  "currency": { "cp": 0, "sp": 0, "ep": 0, "gp": 15, "pp": 0 },
  "state": {
    "hpCurrent": 27, "hpTemp": 0,
    "hitDiceSpent": { "d6": 0 },
    "slotsSpent": { "1": 0, "2": 0, "3": 0 },
    "pactSlotsSpent": 0,
    "resources": { "srd-5.1:feature:arcane-recovery": 0 },
    "deathSaves": { "success": 0, "failure": 0 },
    "conditions": [], "exhaustion": 0, "inspiration": false
  },
  "progression": { "mode": "xp", "xp": 6500 },
  "details": {
    "alignment": "neutral-good", "age": "", "height": "", "weight": "", "eyes": "", "skin": "", "hair": "",
    "personalityTraits": "", "ideals": "", "bonds": "", "flaws": "", "backstory": "", "portrait": null
  },
  "notes": "",
  "createdAt": "2026-12-05T18:00:00-03:00",
  "updatedAt": "2026-12-05T18:00:00-03:00"
}
```

## 5. Campanha

| Entidade | Campos principais |
|---|---|
| `Campaign` | id, name, synopsis, gmName, gmIsBrom, sources[], status, coverImage?, characterIds[], referenceCharacters[] (documentos somente leitura), createdAt, updatedAt |
| `SessionLog` | id, campaignId, number, date, title, summary (Markdown), xpAwarded?, loot[] |
| `CampaignNote` | id, campaignId, kind (`npc`, `location`, `quest`, `faction`, `note`), title, body, status? (missões), tags[] |

## 6. Aventura do Brom

| Entidade | Campos principais |
|---|---|
| `Adventure` | id, mode (`oneShot` / `campaign`), title, characterId, campaignId?, sessionZero (tom, duração, linhas, véus), blueprint (roteiro oculto, JSON), worldState (cena atual, objetivos, PNJs ativos, combate), summary (resumo contínuo), status, provider/model usados, tokenUsage |
| `Turn` | id, adventureId, index, role (`player`, `brom`, `tool`, `system`), content, toolCalls?, events[] (eventos de estado aplicados, para desfazer), createdAt |
| `MemoryEntry` | id, adventureId/campaignId, kind (`chronicle`, `npc`, `location`, `faction`, `quest`, `fact`), title, body, keywords[], sessionIndex, editedByUser |

## 7. Tabelas Drift (proposta inicial)

| Tabela | Conteúdo |
|---|---|
| `content_packs` | id, name, version, rulesVersion, enabled, isBuiltIn, manifestJson, importedAt |
| `content_entries` | id (PK), packId, type, nameEn, namePt, searchText (normalizado, sem acentos), dataJson |
| `characters` | id, name, summary (raça/classes), totalLevel, documentJson, schemaVersion, updatedAt |
| `campaigns` | id, name, status, documentJson, updatedAt |
| `campaign_characters` | campaignId, characterId |
| `session_logs`, `campaign_notes` | conforme seção 5 |
| `adventures` | id, mode, title, characterId, campaignId, status, stateJson, updatedAt |
| `adventure_turns` | id, adventureId, idx, role, contentJson |
| `memory_entries` | id, scopeId, kind, title, body, keywords, sessionIndex |
| `settings` | key, valueJson (exceto chaves de API, que ficam no secure storage) |
| `sync_tombstones` *(v8)* | entityType, entityId, deletedAt (marcação local para propagação de exclusões na nuvem) |

## 8. Espelho em nuvem no Supabase Postgres (`supabase/migrations/`)

Quando conectado ao Supabase Auth (`supabase_flutter`), os registros do usuário são sincronizados bidirecionalmente (*last-write-wins* por `updated_at`, com `deleted_at` para exclusões) em tabelas escopadas por `user_id` (`auth.uid()`) e protegidas por **RLS estrita (`TO authenticated`, `(select auth.uid()) = user_id`)** com acesso `anon` revogado:

- `profiles` (`id = auth.uid()`, `preferences` sem chaves de API)
- `user_content_packs`, `user_favorites`
- `characters`, `campaigns`, `session_logs`, `campaign_notes`
- `advisor_threads`, `adventures`, `memory_entries`

Chaves BYOK de IA (`SecureKeyStore`) nunca são persistidas nem enviadas ao Supabase.
