# 03 · Motor de Regras 5e (SRD 5.1)

Este documento especifica o pacote **`packages/dnd_rules`**, responsável por calcular toda a ficha de personagem, validar escolhas e executar transições de estado de jogo seguindo exclusivamente o **SRD 5.1 (D&D 5e 2014)**.

> **Regras de ouro (`AGENTS.md`):**
> - Dart puro: sem `flutter`, sem `dart:io`, sem acesso a banco ou rede.
> - 100% determinístico: qualquer aleatoriedade passa por um `DiceRoller` injetável.
> - Orientado a dados: o motor lê classes, sub-raças, características e progressões do `ContentIndex` (nunca hardcoda tabelas de progressão de classe que existem nos pacotes).

---

## 1. Contrato de API

```dart
// Entrada imutável -> Saída imutável
ComputedCharacterSheet computeSheet(
  CharacterDocument character,
  ContentIndex content,
);

List<RuleIssue> validateBuild(
  CharacterDocument character,
  ContentIndex content,
);

Eligibility canLearnSpell(
  CharacterDocument character,
  SpellEntry spell,
  ContentRef classRef,
  ContentIndex content,
);

MulticlassCheck canMulticlass(
  CharacterDocument character,
  ClassEntry targetClass,
  ContentIndex content,
);

// Transições puras de estado em jogo (suportam Desfazer)
StateTransition<CharacterState> applyDamage(
  CharacterState state,
  int amount,
  DamageType type,
  String source,
);
```

### 1.1 `Breakdown` (explicação de valores derivados, `RF-PER-003`)

Todo valor calculado expõe `total` e `List<BreakdownPart>` (`label`, `value`, `originRef?`), permitindo mostrar ao toque exatamente de onde veio cada número:

- Exemplo CA 16: `Armadura (Cota de Escamas): 14` + `Destreza (máx. +2): +2` = `16`.
- Exemplo Furtividade +7: `Destreza: +2` + `Especialização (2× BP): +4` + `Capa Élfica` (observação).

### 1.2 Níveis de `RuleIssue` (`RF-PER-016`, `RF-PER-018`)

| Severidade | Significado | Exemplo |
|---|---|---|
| `pendingChoice` | Escolha obrigatória ainda não preenchida | "Faltam 2 perícias de Ladino (nível 1)" |
| `warning` | Desvio de regra tolerado ou atenção em jogo | "Sem proficiência na armadura equipada", "Carga excedida" |
| `error` | Violação de regra (bloqueia conclusão no modo padrão; vira `warning` em `freeMode`) | "Compra de Pontos excedeu 27 pontos", "Pré-requisito de multiclasse não atendido" |

---

## 2. Atributos e geração (`RF-PER-011`, `RF-PER-012`)

### 2.1 Fórmula de modificador

$$\text{mod}(v) = \left\lfloor \frac{v - 10}{2} \right\rfloor$$

- Exemplos: `8 → −1`, `9 → −1`, `10 → 0`, `11 → 0`, `15 → +2`, `20 → +5`.

### 2.2 Teto de atributo

- Padrão para personagens: **20**.
- Características específicas ou itens mágicos podem elevar o teto (ex.: *Campeão Primitivo* do Bárbaro nível 20 eleva `FOR` e `CON` e seus tetos em +4, até **24**; itens como *Cinturão da Força do Gigante* fixam um valor mínimo se maior que o atual).

### 2.3 Métodos de geração de atributos base

| Método | Regra | Validação (`freeMode == false`) |
|---|---|---|
| **Compra de Pontos (`pointBuy`)** | Orçamento **27 pontos**; valores base entre **8 e 15** antes de bônus raciais. | Soma dos custos ≤ 27 e todos os valores em `8..15`. |
| **Conjunto Padrão (`standardArray`)** | Distribuição exata de `[15, 14, 13, 12, 10, 8]` entre os 6 atributos. | Multiconjunto dos 6 valores base igual a `{8,10,12,13,14,15}`. |
| **Rolagem (`rolled`)** | 6 conjuntos de `4d6`, descartando o menor dado (`4d6kh3`), alocados livremente. | Cada valor em `3..18` (e registro das rolagens quando feitas no app). |
| **Manual (`manual`)** | Entrada livre. | Só disponível quando `freeMode == true`. |

Tabela de custo da **Compra de Pontos**:

| Valor base | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **Custo** | 0 | 1 | 2 | 3 | 4 | 5 | 7 | 9 |

### 2.4 Bônus raciais e Aumento de Valor de Atributo (`ASI`)

- Bônus fixos da raça/sub-raça (`abilityBonus`) e escolhas (`abilityBonusChoice`, ex.: Meio-Elfo `+1` em dois atributos distintos, exceto `CAR`) são somados ao base.
- Cada `abilityScoreImprovement` (nos níveis definidos pela classe, tipicamente 4, 8, 12, 16, 19; Guerreiro também 6, 14; Ladino também 10) permite:
  - `+2` em um atributo (respeitando o teto), **ou**
  - `+1` em dois atributos (podem ser diferentes ou validados contra o teto), **ou**
  - `1 Talento` (no SRD 5.1 apenas *Agarrador*, mas pacotes importados podem trazer outros talentos com pré-requisitos validados).

---

## 3. Bônus de Proficiência (`BP`) e Tabela de XP

### 3.1 Fórmula do Bônus de Proficiência

Calculado sempre pelo **nível total** do personagem (`totalLevel = levels.length`, soma de todas as classes):

$$BP = 2 + \left\lfloor \frac{\text{totalLevel} - 1}{4} \right\rfloor$$

### 3.2 Tabela de Progressão (SRD 5.1)

| Nível total | XP mínimo | `BP` | Nível total | XP mínimo | `BP` |
|---:|---:|---:|---:|---:|---:|
| 1 | 0 | +2 | 11 | 85.000 | +4 |
| 2 | 300 | +2 | 12 | 100.000 | +4 |
| 3 | 900 | +2 | 13 | 120.000 | +5 |
| 4 | 2.700 | +2 | 14 | 140.000 | +5 |
| 5 | 6.500 | +3 | 15 | 165.000 | +5 |
| 6 | 14.000 | +3 | 16 | 195.000 | +5 |
| 7 | 23.000 | +3 | 17 | 225.000 | +6 |
| 8 | 34.000 | +3 | 18 | 265.000 | +6 |
| 9 | 48.000 | +4 | 19 | 305.000 | +6 |
| 10 | 64.000 | +4 | 20 | 355.000 | +6 |

---

## 4. Pontos de Vida (`PV`) e Dados de Vida (`DV`)

### 4.1 Cálculo de `PV` máximos

Para cada entrada `i` em `character.levels` (onde `i == 0` é o **1º nível total** do personagem):

1. Base do nível `0`: `hitDie` (valor máximo do dado da classe inicial) + `modCon`.
2. Base do nível `i > 0`:
   - se `hp.method == average`: `(hitDie ~/ 2) + 1` (d6→4, d8→5, d10→6, d12→7),
   - se `hp.method == roll`: `hp.value` (validado em `1..hitDie`),
   - soma `modCon`, aplicando a **errata oficial do SRD 5.1**: cada nível após o 1º concede no **mínimo 1 PV** (`max(1, base + modCon)`).
3. Soma de bônus por nível vindos de características/efeitos `hpPerLevel`:
   - ex.: *Tenacidade Anã* (Anão da Colina): `+1 * totalLevel`;
   - ex.: *Resiliência Dracônica* (Feiticeiro): `+1 * sorcererLevel`.
4. Se `CON` mudar (por `ASI`, item ou efeito), todo o histórico de `PV` máximos é recalculado **retroativamente** usando o novo `modCon`.

### 4.2 Dados de Vida (`DV`)

Agrupados por tipo de dado (`d6`, `d8`, `d10`, `d12`) segundo os níveis de cada classe. Ex.: Clérigo 3 / Mago 2 possui `3d8` + `2d6`.

---

## 5. Classe de Armadura (`CA`)

Em D&D 5e, **fórmulas base de CA não se acumulam**; aplica-se a fórmula válida de **maior valor**, somando-se depois os bônus aditivos.

### 5.1 Fórmulas base candidatas

| Situação | Fórmula base | Condição de validade |
|---|---|---|
| Sem armadura (padrão) | `10 + modDes` | Nenhuma armadura equipada |
| Armadura leve | `baseAc + modDes` | Armadura leve equipada |
| Armadura média | `baseAc + min(modDes, 2)` | Armadura média equipada |
| Armadura pesada | `baseAc` | Armadura pesada equipada (não usa `modDes`) |
| *Defesa sem Armadura* (Bárbaro) | `10 + modDes + modCon` | Sem armadura (escudo permitido) |
| *Defesa sem Armadura* (Monge) | `10 + modDes + modSab` | Sem armadura **e** sem escudo |
| *Resiliência Dracônica* (Feiticeiro) | `13 + modDes` | Sem armadura |
| Outras fórmulas (`acFormula`) | Conforme definição | Conforme `when` do efeito |

### 5.2 Modificadores aditivos (acumuláveis se distintos)

- **Escudo:** `+2` (máximo 1 escudo equipado).
- **Bônus mágico** de armadura e/ou escudo (`magicBonus.ac`).
- **Estilo de Combate: Defesa:** `+1` se estiver usando qualquer armadura.
- Efeitos de itens/características `acBonus` (ex.: *Anel de Proteção* `+1`, *Braçadeiras de Defesa* `+2` se sem armadura e sem escudo).

### 5.3 Penalidades e avisos de armadura

- **Sem proficiência na armadura/escudo equipado:** gera `warning` (*desvantagem em qualquer teste de atributo, salvaguarda ou ataque que use FOR ou DES, e impossibilidade de conjurar magias*).
- **Armadura pesada com `FOR < strengthReq`:** gera `warning` e aplica **−3 m (−10 ft)** ao deslocamento (exceto Anão, cuja característica anula essa penalidade).

---

## 6. Perícias, Salvaguardas, Passivas e Iniciativa

Para cada perícia $s$ associada ao atributo $a$:

$$\text{bônus}(s) = \text{mod}(a) + m \cdot BP + \text{bonusExtras}(s)$$

Onde o multiplicador $m$ é o maior aplicável entre:
- `2` se tiver **Especialização** (*Expertise*) na perícia;
- `1` se tiver **Proficiência** na perícia;
- `0,5` (arredondado para baixo: `floor(BP / 2)`) se não tiver proficiência, mas possuir característica equivalente à **Versatilidade** (*Jack of All Trades*, Bardo nível 2+) ou **Atleta Extraordinário** (Campeão nível 7+, apenas para FOR/DES/CON sem proficiência, usando `ceil(BP / 2)` — arredondamento para cima conforme SRD!).

- **Perícia Passiva:** `10 + bônus(s)` (exibida em destaque para **Percepção Passiva**; +5 com vantagem, −5 com desvantagem).
- **Salvaguardas:** `mod(a) + (proficiente ? BP : 0) + bônus de características/itens` (ex.: *Aura de Proteção* do Paladino nível 6+ soma `max(1, modCar)` em todas as salvaguardas).
- **Iniciativa:** `modDes + bônus aplicáveis` (Versatilidade soma `floor(BP / 2)`; Atleta Extraordinário soma `ceil(BP / 2)`).

---

## 7. Ataques com armas e ataques mágicos

Para cada arma equipada (ou ataque desarmado):

1. **Atributo de ataque e dano:**
   - Arma corpo a corpo: `FOR`; se tiver propriedade **Acuidade** (*Finesse*), escolhe `max(FOR, DES)`.
   - Arma à distância: `DES`.
   - Arma de Monge ou ataque desarmado com **Artes Marciais**: escolhe `max(FOR, DES)` e usa o maior entre o dado da arma e o dado da tabela de Artes Marciais (`1d4` → `1d10`).
2. **Bônus de acerto:** `modAtributo + (proficiente ? BP : 0) + magicBonus.attack + bônus de estilo/efeito` (ex.: Estilo *Arquearia* `+2` com armas à distância).
3. **Dano:** `dadoDaArma + modAtributo + magicBonus.damage + bônus de estilo/efeito` (ex.: Estilo *Duelismo* `+2` quando uma mão tem arma corpo a corpo e a outra não tem arma).
   - **Mão secundária (combate com duas armas):** não soma `modAtributo` positivo ao dano (a menos que possua o Estilo *Combate com Duas Armas*).

---

## 8. Conjuração e Multiclasse de Conjuradores (`RF-PER-022`, `RF-MAG-020`)

### 8.1 CD e Ataque Mágico

Calculados **por classe conjuradora** $c$ com atributo de conjuração $a_c$:

- `CD de magia(c) = 8 + BP + mod(a_c) + magicBonus`
- `Ataque mágico(c) = BP + mod(a_c) + magicBonus`

### 8.2 Espaços de Magia (tabela padrão SRD 5.1, níveis 1–20)

| Nível de conjurador | 1º | 2º | 3º | 4º | 5º | 6º | 7º | 8º | 9º |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 2 | — | — | — | — | — | — | — | — |
| 2 | 3 | — | — | — | — | — | — | — | — |
| 3 | 4 | 2 | — | — | — | — | — | — | — |
| 4 | 4 | 3 | — | — | — | — | — | — | — |
| 5 | 4 | 3 | 2 | — | — | — | — | — | — |
| 6 | 4 | 3 | 3 | — | — | — | — | — | — |
| 7 | 4 | 3 | 3 | 1 | — | — | — | — | — |
| 8 | 4 | 3 | 3 | 2 | — | — | — | — | — |
| 9 | 4 | 3 | 3 | 3 | 1 | — | — | — | — |
| 10 | 4 | 3 | 3 | 3 | 2 | — | — | — | — |
| 11 | 4 | 3 | 3 | 3 | 2 | 1 | — | — | — |
| 12 | 4 | 3 | 3 | 3 | 2 | 1 | — | — | — |
| 13 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | — | — |
| 14 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | — | — |
| 15 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | 1 | — |
| 16 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | 1 | — |
| 17 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | 1 | 1 |
| 18 | 4 | 3 | 3 | 3 | 3 | 1 | 1 | 1 | 1 |
| 19 | 4 | 3 | 3 | 3 | 3 | 2 | 1 | 1 | 1 |
| 20 | 4 | 3 | 3 | 3 | 3 | 2 | 2 | 1 | 1 |

### 8.3 Nível efetivo de conjurador em multiclasse

- **Personagem com 1 classe conjuradora** (não-Pacto):
  - Conjurador completo (`full`: Bardo, Clérigo, Druida, Feiticeiro, Mago): usa o nível na classe diretamente na tabela 8.2.
  - Meio-conjurador (`half`: Paladino, Patrulheiro): níveis 1 = sem espaços; nível $L \ge 2$ usa $\lceil L / 2 \rceil$ na tabela 8.2 (ou a progressão própria da classe).
- **Personagem com 2+ classes com a característica *Conjuração***:
  $$\text{nívelEfetivo} = \sum \text{nível}(\text{full}) + \left\lfloor \frac{\sum \text{nível}(\text{half})}{2} \right\rfloor + \left\lfloor \frac{\sum \text{nível}(\text{third})}{3} \right\rfloor$$
  *(Nota: `third` cobre arquétipos de 1/3 conjuração eventualmente vindos de pacotes importados.)*

### 8.4 Magia de Pacto (Bruxo)

A **Magia de Pacto** é sempre calculada e rastreada **separadamente** dos espaços da tabela 8.2:
- Recupera todos os espaços em **Descanso Curto** e **Descanso Longo**.
- Em multiclasse, espaços de Pacto podem ser gastos para conjurar magias conhecidas/preparadas de outras classes e vice-versa (conforme SRD).

### 8.5 Magias conhecidas, preparadas e grimório (regra de multiclasse)

A elegibilidade e o limite de magias são avaliados **para cada classe individualmente**, como se o personagem fosse apenas daquela classe:
- **Clérigo / Druida / Paladino (`prepared`):** conhece todas da lista até o círculo máximo acessível pelo nível **naquela classe**; pode preparar `max(1, modAtributo + nívelNaClasse)` (Paladino: `max(1, modCar + floor(nívelPaladino / 2))`).
- **Mago (`spellbook`):** copia magias para o grimório (inicia com 6 de 1º círculo no nível 1 e ganha +2 por nível de Mago, mais cópias encontradas em aventura); prepara `max(1, modInt + nívelMago)` do grimório.
- **Bardo / Feiticeiro / Patrulheiro / Bruxo (`known`):** número fixo de magias conhecidas pela tabela da classe (lida dos dados do pacote).
- **Magias concedidas (`spellGrant`):** ex. Domínio da Vida — sempre preparadas e **não contam** no limite.
- **Truques:** conhecidos por classe e/ou raça (ex.: Alto Elfo); o dano de truques escala pelo **nível total do personagem** (níveis 5, 11 e 17).

---

## 9. Multiclasse (SRD 5.1, `RF-PER-021`)

### 9.1 Pré-requisitos de atributo

Para entrar em uma segunda classe, o personagem precisa cumprir o pré-requisito da **classe atual** (ou de todas as classes já possuídas) **e** da **nova classe**:

| Classe | Pré-requisito mínimo | Proficiências ganhas ao entrar por multiclasse |
|---|---|---|
| Bárbaro | `FOR 13` | Escudos, armas simples, armas marciais |
| Bardo | `CAR 13` | Armaduras leves, 1 perícia à escolha, 1 instrumento musical |
| Bruxo | `CAR 13` | Armaduras leves, armas simples |
| Clérigo | `SAB 13` | Armaduras leves, armaduras médias, escudos |
| Druida | `SAB 13` | Armaduras leves, armaduras médias, escudos (não-metálicos) |
| Feiticeiro | `CAR 13` | Nenhuma |
| Guerreiro | `FOR 13` **ou** `DES 13` | Armaduras leves, armaduras médias, escudos, armas simples, armas marciais |
| Ladino | `DES 13` | Armaduras leves, 1 perícia da lista de Ladino, ferramentas de ladrão |
| Mago | `INT 13` | Nenhuma |
| Monge | `DES 13` **e** `SAB 13` | Armas simples, espadas curtas |
| Paladino | `FOR 13` **e** `CAR 13` | Armaduras leves, armaduras médias, escudos, armas simples, armas marciais |
| Patrulheiro | `DES 13` **e** `SAB 13` | Armaduras leves, armaduras médias, escudos, armas simples, armas marciais, 1 perícia da lista |

### 9.2 Regras de não-empilhamento

- **Ataque Extra:** não soma entre classes (exceto regra específica de Guerreiro nível 11/20 usando o maior número de ataques).
- **Defesa sem Armadura:** se o personagem já tiver uma versão (Bárbaro ou Monge), não recebe a outra ao multiclassar.
- **Canalizar Divindade:** usos por descanso usam a maior progressão entre as classes que concedem o recurso; os efeitos disponíveis se somam.

---

## 10. Inventário, Sintonização e Carga (`RF-ITM-022`, `RF-ITM-024`)

- **Sintonização:** máximo de **3 itens** sintonizados simultaneamente (4º bloqueado salvo se `freeMode == true`, gerando `warning`).
- **Capacidade de carga:**
  - `capacidadeLb = valorForca * 15` (multiplicada por 2 se Grande, ÷2 se Minúsculo).
  - Empurrar, arrastar ou erguer: `valorForca * 30` lb.
  - Peso total = `soma(item.weightLb * qty)` + `totalMoedas / 50` lb (50 moedas = 1 lb).
  - Se `pesoTotalLb > capacidadeLb`, o motor emite `warning` de sobrecarga (não bloqueia adição de item).

---

## 11. Descansos e Estado em Jogo (`RF-PER-004`, `RF-PER-005`)

### 11.1 Dano, Cura e 0 PV

- **Dano:** subtrai primeiro de `hpTemp`; o restante vai para `hpCurrent` (mínimo `0`).
  - Se `danoRestante >= hpMax` após zerar `hpCurrent`, registra evento de **morte instantânea** (alerta na ficha/Brom).
  - Ao chegar a `0 PV`, zera `deathSaves` (`success: 0, failure: 0`) e marca condição `unconscious` (sugerida).
- **Cura:** soma a `hpCurrent` até o teto `hpMax` (nunca altera `hpTemp`). Se estava a `0 PV` e recebe cura > 0, zera `deathSaves` e remove `unconscious`.
- **PV Temporários:** nunca se somam; mantém-se `max(atual, novo)`.

### 11.2 Descanso Curto (`shortRest`)

- Jogador escolhe quantos `Dados de Vida` disponíveis quer gastar; cada dado recupera `max(0, rolagem + modCon)` até `hpMax`.
- Recupera todos os espaços de **Magia de Pacto**.
- Recupera recursos marcados como `shortRest` (ex.: *Ki*, *Segundo Fôlego*, *Canalizar Divindade*).

### 11.3 Descanso Longo (`longRest`)

- `hpCurrent = hpMax` e `hpTemp = 0`.
- Recupera Dados de Vida gastos até `max(1, floor(totalLevel / 2))` (priorizando os maiores dados ou escolha do jogador).
- Zera todos os `slotsSpent`, `pactSlotsSpent` e recursos `shortRest`/`longRest`.
- Reduz `exhaustion` em `1` (se ≥ 1).

### 11.4 Exaustão (níveis 1–6)

| Nível | Efeito acumulativo (SRD 5.1) |
|---:|---|
| 1 | Desvantagem em testes de atributo |
| 2 | Deslocamento reduzido à metade |
| 3 | Desvantagem em jogadas de ataque e salvaguardas |
| 4 | Pontos de vida máximos reduzidos à metade |
| 5 | Deslocamento reduzido a 0 |
| 6 | Morte |

*(Quando `exhaustion >= 4`, o motor aplica automaticamente a redução pela metade em `hpMax`.)*

---

## 12. Suíte de Testes Obrigatórios (`RNF-QLD-002`)

Toda regra implementada em `packages/dnd_rules` deve ter testes unitários citando a seção correspondente do `SRD_CC_v5.1.pdf`, cobrindo no mínimo:

- Modificadores de atributo (`1..30`) e validação de Compra de Pontos / Conjunto Padrão.
- Fórmulas de CA e não-empilhamento (armadura pesada sem FOR mínima, Bárbaro com escudo vs Monge com escudo, Feiticeiro Dracônico).
- PV com CON negativa (mínimo 1 por nível), alteração retroativa de CON e bônus por nível (Anão da Colina).
- Perícias com Proficiência, Especialização, Versatilidade do Bardo e Atleta Extraordinário.
- Ataques com Acuidade, Artes Marciais e Estilo Duelismo / Arquearia.
- Multiclasse: pré-requisitos (inclusive `FOR ou DES` do Guerreiro), proficiências parciais e o caso canônico **Clérigo 3 / Mago 2** (espaços de 3º círculo no pool, porém apenas magias até 2º círculo de Clérigo e 1º círculo de Mago).
- Magia de Pacto combinada com Conjuração padrão (ex.: Bruxo 2 / Feiticeiro 3).
- Carga (incluindo peso das moedas), limite de 3 sintonizações, Descanso Curto/Longo e dano massivo.
