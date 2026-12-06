# 05 · Exportação, Importação e Backup

Este documento especifica todos os formatos de intercâmbio do app (`RF-EXP-*`): **JSON** de personagem, **Markdown** de personagem, **PDF** próprio, **Campanha**, **Backup completo** e **crônica do Brom**.

---

## 1. Personagem em JSON (`.bromchar.json`, `RF-EXP-001`, `RF-EXP-002`)

### 1.1 Envelope versionado

O arquivo exportado envolve o `CharacterDocument` (definido em [02-modelo-de-dados.md](02-modelo-de-dados.md)) com metadados de versão e conteúdo personalizado embutido:

```jsonc
{
  "format": "brom.character",
  "schemaVersion": 1,
  "exportedAt": "2026-12-05T19:00:00-03:00",
  "appVersion": "0.1.0",
  "requiredPacks": [
    { "id": "srd-5.1", "name": "SRD 5.1 (pt-BR)", "version": "1.0.0" }
  ],
  "embeddedCustomContent": [
    // Todas as entradas de "my-content" referenciadas pelo personagem
    // (ex.: magias e itens personalizados), garantindo autossuficiência ao compartilhar.
  ],
  "character": {
    // CharacterDocument completo (escolhas, inventário, estado, detalhes)
  }
}
```

### 1.2 Migrações de schema (`RNF-DAT-004`)

- Ao importar um arquivo com `schemaVersion < currentSchemaVersion`, o app executa um `MigrationPipeline` sequencial (`v1 → v2 → ...`) antes de desserializar o `CharacterDocument`.
- Se `schemaVersion > currentSchemaVersion`, o app rejeita com mensagem clara informando que o arquivo foi criado em uma versão mais nova do Brom.
- Toda versão de schema descontinuada mantém um *golden fixture* em `test/fixtures/schemas/` com teste de migração obrigatório.

### 1.3 Regras de importação

| Situação | Comportamento |
|---|---|
| **UUID novo** | Importa normalmente como personagem jogável. |
| **UUID já existe localmente** | Pergunta ao usuário: *Substituir existente* ou *Importar como cópia (novo UUID)*. |
| **Conteúdo em `embeddedCustomContent`** | Se não existir em `Meu Conteúdo`, importa para `my-content` (ou pergunta se já existir com mesmo ID). |
| **Pacote externo em `requiredPacks` não instalado** | Avisa quais pacotes faltam; permite concluir mantendo os IDs intactos e exibindo selo **`Conteúdo ausente`** nos itens/magias não resolvidos. |
| **Importação em Campanha (`RF-CAM-003`)** | Permite importar o `.bromchar.json` diretamente como **cópia de referência** (somente leitura) para visualizar a ficha dos colegas de mesa. |

---

## 2. Personagem em Markdown (`.md`, `RF-EXP-003`)

Formato limpo pensado para colar no Discord, Obsidian ou Notion. Gerado a partir do `ComputedCharacterSheet` usando os termos do [glossário](../glossario.md):

```markdown
# Elara Vento-Prata
**Alta Elfa · Mago 5** · Antecedente: Acólito · Neutro e Bom (`srd-5.1`)

- **CA:** 12 | **PV:** 27/27 | **Iniciativa:** +2 | **Deslocamento:** 9 m | **BP:** +3
- **Percepção Passiva:** 13 | **Dados de Vida:** 5d6

## Atributos e Salvaguardas
| Atributo | Valor | Mod. | Salvaguarda |
|---|---:|---:|---:|
| FOR | 8 | −1 | −1 |
| DES | 14 | +2 | +2 |
| CON | 13 | +1 | +1 |
| **INT** | 18 | +4 | **+7** |
| **SAB** | 12 | +1 | **+4** |
| CAR | 10 | +0 | +0 |

## Perícias (proficientes em negrito)
**Arcanismo +7**, **História +7**, **Intuição +4**, **Religião +7** ...

## Ataques
- **Adaga:** +5 para acertar, 1d4+2 perfurante
- **Raio de Fogo:** +7 para acertar, 2d10 ígneo

## Conjuração (Mago — INT · CD 15 · Ataque +7)
- **Espaços de Magia:** 1º (4) · 2º (3) · 3º (2)
- **Truques:** *Luz*, *Mãos Mágicas*, *Prestidigitação*, *Raio de Fogo*
- **1º Círculo:** *Armadura Arcana* (P), *Mísseis Mágicos* (P), *Detectar Magia* (R)
...
```

---

## 3. Personagem em PDF (`.pdf`, `RF-EXP-004`, `RNF-PER-004`)

Layout próprio de **até 3 páginas A4**, inspirado na ficha clássica 5e, sem redistribuir arquivos ou marcas da Wizards of the Coast (ver [ADR 0006](../adr/0006-exportacao-pdf-layout-proprio.md)). Construído com os pacotes `pdf` + `printing` e fontes empacotadas (`Cinzel`, `Inter`, `Alegreya`) para total compatibilidade offline em Android e Web.

### 3.1 Estrutura das páginas

| Página | Conteúdo |
|---|---|
| **Página 1 · Ficha Principal** | Cabeçalho (nome, raça, classes/níveis, antecedente, alinhamento, XP); coluna de 6 Atributos + Salvaguardas + 18 Perícias + Percepção Passiva + Inspiração + BP; bloco de Combate (CA, Iniciativa, Deslocamento, PV máximos/atuais/temporários, Dados de Vida, Salvaguardas Contra Morte); Ataques; Características principais; Proficiências e Idiomas. |
| **Página 2 · Detalhes e Inventário** | Retrato (se houver) e aparência; Traços de Personalidade, Ideais, Vínculos, Defeitos e História; Inventário tabular (item, qtd., peso, equipado, sintonizado); Moedas e Capacidade de Carga; Notas livres. |
| **Página 3 · Grimório e Magias** | Gerada **apenas se o personagem possuir magias ou conjuração**. Cabeçalho por classe conjuradora (Atributo, CD, Ataque Mágico); Espaços de Magia por círculo (e Magia de Pacto separada); Truques e magias agrupadas por círculo com marcadores `[P]` Preparada, `[C]` Concentração e `[R]` Ritual. |

### 3.2 Notas técnicas Android + Web

- Zero uso de `dart:io`; o gerador recebe apenas `ComputedCharacterSheet`, `CharacterDocument` e bytes do retrato opcional, devolvendo `Future<Uint8List>`.
- No Android, rodar a geração em `Isolate.run` para não bloquear a UI; na Web, execução assíncrona mantendo meta ≤ 3 s (`RNF-PER-004`).
- Rodapé discreto em cada página: *"Gerado por Brom · Regras D&D 5e SRD 5.1 (CC-BY-4.0)"*.

---

## 4. Exportação e entrega multiplataforma (`RF-EXP-005`)

Abstraída em `lib/core/platform/file_export.dart` via *conditional imports*:
- **Android:** grava em diretório temporário e aciona `Share.shareXFiles` (`share_plus`).
- **Web:** cria `Blob` + link de download imediato com nome sugerido (`elara-vento-prata.bromchar.json`, `.md` ou `.pdf`).

---

## 5. Campanha (`.bromcampaign.json`, `RF-CAM-006`)

```jsonc
{
  "format": "brom.campaign",
  "schemaVersion": 1,
  "exportedAt": "2026-12-05T19:00:00-03:00",
  "campaign": { /* Campaign */ },
  "sessionLogs": [ /* SessionLog[] */ ],
  "notes": [ /* CampaignNote[] */ ],
  "characterSnapshots": [ /* CharacterDocument[] como referência */ ]
}
```

Ao importar em outro dispositivo do grupo, os `characterSnapshots` entram automaticamente como **cópias de referência** (sem sobrescrever personagens editáveis locais de mesmo UUID, a menos que o usuário peça).

---

## 6. Backup completo e restauração (`RF-EXP-006`, `RF-EXP-007`)

### 6.1 Formato (`.brombackup.json`)

```jsonc
{
  "format": "brom.backup",
  "schemaVersion": 1,
  "exportedAt": "2026-12-05T19:00:00-03:00",
  "appVersion": "0.1.0",
  "data": {
    "importedPacks": [ /* .brompack.json[] dos pacotes importados */ ],
    "myContent": [ /* entradas criadas pelo usuário */ ],
    "characters": [ /* CharacterDocument[] */ ],
    "campaigns": [ /* Campaign[], SessionLog[], CampaignNote[] */ ],
    "adventures": [ /* Adventure[], Turn[], MemoryEntry[] */ ],
    "preferences": { /* tema, unidades, provedor/modelo padrão */ }
  }
}
```

> **Regra de segurança (`RNF-SEG-002`):** chaves de API **NUNCA** são incluídas no backup. Após restaurar um backup em um dispositivo novo, o usuário reinforma sua chave nas Configurações.

### 6.2 Modos de restauração e lembrete

- **Substituir tudo:** limpa o banco local (mantendo o `srd-5.1` embutido) e restaura o backup em transação atômica.
- **Mesclar por UUID:** adiciona registros inexistentes e, para UUIDs em conflito, mantém o `updatedAt` mais recente (mostrando resumo antes de confirmar).
- **Lembrete na Web (`RF-EXP-007`):** se passarem mais de **7 dias** desde o último backup com alterações locais na Web (ou após criar 1º personagem/campanha), exibir banner discreto recomendando exportar um backup para evitar perda ao limpar dados do navegador.

---

## 7. Crônica de aventura do Brom em Markdown (`RF-EXP-008`)

Exporta a aventura jogada com o Brom como uma história legível:
- Título, modo (*One-shot* / *Campanha*), data, personagem utilizado e resumo.
- Turnos em ordem cronológica: falas do Brom em texto corrido, ações do jogador em destaque (`> **Elara:** ...`) e eventos mecânicos em citações compactas (`🎲 Atletismo: 17 + 3 = 20 (Sucesso)`).
