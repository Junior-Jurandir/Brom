# Glossário pt-BR ↔ EN

Este glossário define a **terminologia canônica** do projeto **Brom** para:
- textos de interface (`lib/l10n/app_pt.arb`),
- documentação (`docs/`),
- prompts e ferramentas do Brom (`packages/brom_ai`),
- chaves de código e slugs em inglês (`packages/content_model` e `packages/dnd_rules`).

> **Regra:** conforme `AGENTS.md`, em caso de dúvida entre duas traduções possíveis, **este documento manda** (`RNF-I18N-001`, `RNF-I18N-002`).

---

## Notas sobre variações em `referencias/decito-dnd5e-pt-br`

Ao inspecionar o módulo de tradução do Foundry VTT (`decito-dnd5e-pt-br`), encontram-se algumas variações internas (por exemplo, entre `lang/pt-BR.json` e descrições HTML dos compêndios). O app adota um único termo canônico na UI, mantendo sinônimos na busca quando útil:

| Variações encontradas na referência | Termo canônico no Brom | Observação |
|---|---|---|
| *Salvaguarda* / *Teste de Resistência* | **Salvaguarda** | Alinhado ao `lang/pt-BR.json` e maioria das magias. |
| *Círculo* / *Nível* (de magia) | **Círculo** (1º a 9º Círculo) | Evita ambiguidade com *Nível de personagem* e *Nível de classe*. |
| *Adestrar Animais* / *Lidar com Animais* | **Adestrar Animais** | Alinhado a `DND5E.SkillAni` no `lang/pt-BR.json`. |
| *Dragonborn* (em nome de pasta) | **Draconato** | Tradução padrão em pt-BR para a raça `dragonborn`. |
| *Halfling* (em nome de pasta) | **Pequenino** | Alinhado ao `folders` de `dnd5e.races.json`. |
| *Dano de Ácido* / *Dano Ácido* | **Ácido** (dano *Ácido*) | Padronização adjetiva para todos os 13 tipos de dano. |

---

## 1. Atributos (6)

| pt-BR | Sigla pt-BR | EN | Chave de código (`Ability`) |
|---|---|---|---|
| Força | `FOR` | Strength | `str` |
| Destreza | `DES` | Dexterity | `dex` |
| Constituição | `CON` | Constitution | `con` |
| Inteligência | `INT` | Intelligence | `int` |
| Sabedoria | `SAB` | Wisdom | `wis` |
| Carisma | `CAR` | Charisma | `cha` |

---

## 2. Perícias (18)

| pt-BR | Atributo padrão | EN | Chave de código (`Skill`) |
|---|---|---|---|
| Acrobacia | DES (`dex`) | Acrobatics | `acrobatics` |
| Adestrar Animais | SAB (`wis`) | Animal Handling | `animalHandling` |
| Arcanismo | INT (`int`) | Arcana | `arcana` |
| Atletismo | FOR (`str`) | Athletics | `athletics` |
| Atuação | CAR (`cha`) | Performance | `performance` |
| Enganação | CAR (`cha`) | Deception | `deception` |
| Furtividade | DES (`dex`) | Stealth | `stealth` |
| História | INT (`int`) | History | `history` |
| Intimidação | CAR (`cha`) | Intimidation | `intimidation` |
| Intuição | SAB (`wis`) | Insight | `insight` |
| Investigação | INT (`int`) | Investigation | `investigation` |
| Medicina | SAB (`wis`) | Medicine | `medicine` |
| Natureza | INT (`int`) | Nature | `nature` |
| Percepção | SAB (`wis`) | Perception | `perception` |
| Persuasão | CAR (`cha`) | Persuasion | `persuasion` |
| Prestidigitação | DES (`dex`) | Sleight of Hand | `sleightOfHand` |
| Religião | INT (`int`) | Religion | `religion` |
| Sobrevivência | SAB (`wis`) | Survival | `survival` |

---

## 3. Conceitos de ficha e combate

| pt-BR | Sigla | EN | Chave / observação |
|---|---|---|---|
| Classe de Armadura | `CA` | Armor Class | `armorClass` (`ac`) |
| Pontos de Vida | `PV` | Hit Points | `hitPoints` (`hp`) |
| Pontos de Vida Temporários | `PV Temp.` | Temporary Hit Points | `tempHitPoints` (`hpTemp`) |
| Dados de Vida | `DV` | Hit Dice | `hitDice` |
| Bônus de Proficiência | `BP` | Proficiency Bonus | `proficiencyBonus` |
| Salvaguarda | `Salv.` | Saving Throw | `savingThrow` |
| Salvaguarda Contra Morte | — | Death Saving Throw | `deathSaves` |
| Iniciativa | `Inic.` | Initiative | `initiative` |
| Deslocamento | `Desl.` | Speed | `speed` |
| Inspiração | — | Inspiration | `inspiration` |
| Vantagem | — | Advantage | `advantage` |
| Desvantagem | — | Disadvantage | `disadvantage` |
| Classe de Dificuldade | `CD` | Difficulty Class | `dc` |
| Acerto Crítico | — | Critical Hit | `criticalHit` |
| Falha Crítica | — | Critical Failure | `criticalFailure` |
| Descanso Curto | — | Short Rest | `shortRest` |
| Descanso Longo | — | Long Rest | `longRest` |
| Sintonização | — | Attunement | `attunement` (limite: 3 itens) |
| Capacidade de Carga | — | Carrying Capacity | `carryingCapacity` |
| Experiência | `XP` | Experience Points | `xp` |
| Nível de Desafio | `ND` | Challenge Rating | `cr` |
| Especialização | — | Expertise | `expertise` (dobra o `BP`) |
| Aumento de Valor de Atributo | `AVA` / `ASI` | Ability Score Improvement | `abilityScoreImprovement` |
| Antecedente | — | Background | `background` |
| Talento | — | Feat | `feat` |

---

## 4. Conjuração e Escolas de Magia (8)

### 4.1 Termos de conjuração

| pt-BR | EN | Chave / observação |
|---|---|---|
| Truque (0º) | Cantrip | `level: 0` |
| 1º a 9º Círculo | 1st to 9th Level | `level: 1..9` |
| Espaço de Magia | Spell Slot | `spellSlots` |
| Magia de Pacto | Pact Magic | `pactMagic` (Bruxo) |
| Concentração | Concentration | `concentration` |
| Ritual | Ritual | `ritual` |
| Componentes (Verbal `V`, Somático `S`, Material `M`) | Components (V, S, M) | `components` |
| Grimório | Spellbook | `spellbook` (Mago) |
| CD de Salvaguarda de Magia | Spell Save DC | `spellSaveDc` |
| Modificador de Ataque Mágico | Spell Attack Modifier | `spellAttackBonus` |
| Em Círculos Superiores | At Higher Levels | `higherLevels` |

### 4.2 Escolas de Magia

| pt-BR | EN | Chave de código (`SpellSchool`) |
|---|---|---|
| Abjuração | Abjuration | `abjuration` |
| Adivinhação | Divination | `divination` |
| Encantamento | Enchantment | `enchantment` |
| Evocação | Evocation | `evocation` |
| Ilusão | Illusion | `illusion` |
| Invocação | Conjuration | `conjuration` |
| Necromancia | Necromancy | `necromancy` |
| Transmutação | Transmutation | `transmutation` |

---

## 5. Tipos de Dano (13)

| pt-BR (adjetivo) | EN | Chave de código (`DamageType`) |
|---|---|---|
| Ácido | Acid | `acid` |
| Contundente | Bludgeoning | `bludgeoning` |
| Cortante | Slashing | `slashing` |
| Elétrico | Lightning | `lightning` |
| Energético | Force | `force` |
| Gélido | Cold | `cold` |
| Ígneo | Fire | `fire` |
| Necrótico | Necrotic | `necrotic` |
| Perfurante | Piercing | `piercing` |
| Psíquico | Psychic | `psychic` |
| Radiante | Radiant | `radiant` |
| Trovejante | Thunder | `thunder` |
| Venenoso | Poison | `poison` |

---

## 6. Condições (15)

| pt-BR | EN | Chave de código (`Condition`) |
|---|---|---|
| Agarrado | Grappled | `grappled` |
| Amedrontado | Frightened | `frightened` |
| Atordoado | Stunned | `stunned` |
| Caído | Prone | `prone` |
| Cego | Blinded | `blinded` |
| Contido | Restrained | `restrained` |
| Enfeitiçado | Charmed | `charmed` |
| Envenenado | Poisoned | `poisoned` |
| Exaustão | Exhaustion | `exhaustion` (níveis 1–6) |
| Incapacitado | Incapacitated | `incapacitated` |
| Inconsciente | Unconscious | `unconscious` |
| Invisível | Invisible | `invisible` |
| Paralisado | Paralyzed | `paralyzed` |
| Petrificado | Petrified | `petrified` |
| Surdo | Deafened | `deafened` |

---

## 7. Tamanhos (6)

| pt-BR | Espaço (SRD) | EN | Chave de código (`CreatureSize`) |
|---|---|---|---|
| Minúsculo | 0,75 m × 0,75 m (2½ × 2½ ft) | Tiny | `tiny` |
| Pequeno | 1,5 m × 1,5 m (5 × 5 ft) | Small | `small` |
| Médio | 1,5 m × 1,5 m (5 × 5 ft) | Medium | `medium` |
| Grande | 3 m × 3 m (10 × 10 ft) | Large | `large` |
| Enorme | 4,5 m × 4,5 m (15 × 15 ft) | Huge | `huge` |
| Colossal | 6 m × 6 m ou maior (20 × 20 ft+) | Gargantuan | `gargantuan` |

---

## 8. Alinhamentos (9)

| pt-BR | Sigla pt-BR | EN | Chave de código (`Alignment`) |
|---|---|---|---|
| Leal e Bom | `LB` | Lawful Good | `lawfulGood` |
| Neutro e Bom | `NB` | Neutral Good | `neutralGood` |
| Caótico e Bom | `CB` | Chaotic Good | `chaoticGood` |
| Leal e Neutro | `LN` | Lawful Neutral | `lawfulNeutral` |
| Neutro | `N` | True Neutral | `trueNeutral` |
| Caótico e Neutro | `CN` | Chaotic Neutral | `chaoticNeutral` |
| Leal e Mau | `LM` | Lawful Evil | `lawfulEvil` |
| Neutro e Mau | `NM` | Neutral Evil | `neutralEvil` |
| Caótico e Mau | `CM` | Chaotic Evil | `chaoticEvil` |

---

## 9. Moedas (5)

1 peça de ouro (`PO`) serve de referência padrão:

| pt-BR | Sigla | EN | Chave | Valor em `PC` | Valor em `PO` |
|---|---|---|---|---:|---:|
| Peça de Cobre | `PC` | Copper Piece (`cp`) | `cp` | 1 | 1/100 |
| Peça de Prata | `PP` | Silver Piece (`sp`) | `sp` | 10 | 1/10 |
| Peça de Electrum | `PE` | Electrum Piece (`ep`) | `ep` | 50 | 1/2 |
| Peça de Ouro | `PO` | Gold Piece (`gp`) | `gp` | 100 | 1 |
| Peça de Platina | `PL` | Platinum Piece (`pp`) | `pp` | 1.000 | 10 |

---

## 10. Raças (9) e Classes (12) do SRD 5.1

### 10.1 Raças do SRD 5.1

| pt-BR | EN | Slug (`srd-5.1:race:<slug>`) |
|---|---|---|
| Anão | Dwarf | `dwarf` |
| Draconato | Dragonborn | `dragonborn` |
| Elfo | Elf | `elf` |
| Gnomo | Gnome | `gnome` |
| Humano | Human | `human` |
| Meio-Elfo | Half-Elf | `half-elf` |
| Meio-Orc | Half-Orc | `half-orc` |
| Pequenino | Halfling | `halfling` |
| Tiferino | Tiefling | `tiefling` |

### 10.2 Classes do SRD 5.1

| pt-BR | EN | Slug (`srd-5.1:class:<slug>`) | Dado de Vida |
|---|---|---|---|
| Bárbaro | Barbarian | `barbarian` | d12 |
| Bardo | Bard | `bard` | d8 |
| Bruxo | Warlock | `warlock` | d8 |
| Clérigo | Cleric | `cleric` | d8 |
| Druida | Druid | `druid` | d8 |
| Feiticeiro | Sorcerer | `sorcerer` | d6 |
| Guerreiro | Fighter | `fighter` | d10 |
| Ladino | Rogue | `rogue` | d8 |
| Mago | Wizard | `wizard` | d6 |
| Monge | Monk | `monk` | d8 |
| Paladino | Paladin | `paladin` | d10 |
| Patrulheiro | Ranger | `ranger` | d10 |

---

## 11. Conversão de unidades (`RNF-I18N-003`, `RF-CFG-005`)

Internamente, todos os pacotes de conteúdo e cálculos do motor usam as **unidades canônicas do SRD** (pés `ft` e libras `lb`). Na camada de apresentação, quando o modo métrico (padrão) está ativo:

| Grandeza | Regra de conversão na UI (métrico) | Exemplos |
|---|---|---|
| **Distância (curta/alcance)** | `metros = pés * 0,3` (equivalente a `1,5 m` por `5 ft`) | `5 ft` → `1,5 m` · `10 ft` → `3 m` · `30 ft` → `9 m` · `60 ft` → `18 m` · `120 ft` → `36 m` |
| **Distância (viagem)** | `1 milha` → `1,5 km` | `24 milhas` → `36 km` |
| **Peso / Carga** | Convenção de mesa em pt-BR: **`0,5 kg` por `1 lb`** (arredondamento limpo compatível com traduções pt-BR e capacidade de carga) | `150 lb` → `75 kg` · `3 lb` → `1,5 kg` |
| **Formato numérico** | Vírgula como separador decimal e ponto para milhar | `1,5 m` · `355.000 XP` |

> O cálculo de capacidade de carga no motor (`FOR × 15 lb`) permanece idêntico em ambos os sistemas de exibição, pois `pesoExibido = pesoLb * 0,5` e `capacidadeExibida = capacidadeLb * 0,5` preservam exatamente a mesma proporção.
