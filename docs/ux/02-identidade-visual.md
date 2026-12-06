# 02 · Identidade Visual

## 1. Conceito

**"Taverna à beira da estrada, à luz da lareira."** Fantasia medieval acolhedora: pergaminho, couro, tinta e brasa. Precisa ser **legível e moderna** (Material 3) sem virar pastiche. Ornamentos aparecem com moderação: em títulos, divisores e na Mesa do Brom.

## 2. Paleta

| Token | Claro | Escuro | Uso |
|---|---|---|---|
| `primary` (Brasa) | `#A4452C` | `#E07A5A` | Ações principais, chama do Brom |
| `secondary` (Ouro Velho) | `#9C7A1E` | `#D9B44A` | Destaques, raridade, selos |
| `tertiary` (Musgo) | `#4F6B3A` | `#8DB07A` | Sucesso, cura, natureza |
| `error` (Sangue) | `#B3261E` | `#F2B8B5` | Dano, erro, falha |
| `surface` (Pergaminho / Noite) | `#F6EFDF` | `#1C1A1F` | Fundo |
| `surfaceContainer` | `#EDE3CC` | `#26232A` | Cartões |
| `onSurface` (Tinta) | `#2B2118` | `#ECE3D3` | Texto |
| `outline` | `#8A7A63` | `#6E6577` | Bordas, divisores |

> Gerar o `ColorScheme` completo do Material 3 a partir da semente **Brasa** e ajustar os tokens acima; validar contraste AA (RNF-ACE-001).

### Cores semânticas de jogo

| Uso | Cor |
|---|---|
| Raridade: Comum / Incomum / Raro / Muito Raro / Lendário / Artefato | cinza / verde / azul / roxo / laranja / vermelho-dourado |
| Escolas de magia | 8 tons discretos usados só em ícones/selos (nunca como única informação) |
| PV | gradiente verde → âmbar → vermelho na barra |

## 3. Tipografia

| Papel | Fonte (Google Fonts, licença OFL) | Uso |
|---|---|---|
| Display / Títulos | **Cinzel** | Nome do personagem, títulos de tela, nome de magias no detalhe |
| Narrativa | **Alegreya** (ou Crimson Pro) | Texto do Brom, descrições de magias/itens |
| Interface | **Inter** (ou Roboto) | Botões, rótulos, números da ficha |
| Números da ficha | Inter com *tabular figures* | Alinhamento de valores |

> As fontes devem ser **empacotadas como assets** (não baixadas em tempo de execução), por causa do modo offline e da geração de PDF.

## 4. Iconografia e imagens

- Material Symbols (Rounded) como base.
- Ícones temáticos customizados (SVG) para: atributos, d20, escolas de magia, tipos de dano, condições.
- Avatar do Brom: ilustração original (velho contador de histórias encapuzado, à luz de uma lareira). Gerar e versionar em `assets/images/brom/`.
- Textura sutil de papel apenas em fundos grandes (opcional, desligável para desempenho).

## 5. Componentes-chave

| Componente | Descrição |
|---|---|
| `AbilityScoreTile` | Atributo (sigla, valor, modificador grande), toque abre breakdown. |
| `StatChip` | CA, PV, Iniciativa, Deslocamento. |
| `SpellSlotTracker` | Bolinhas por círculo, toque marca/desmarca. |
| `SourceBadge` | Selo de fonte (`SRD`, pacote, `Personalizada`). |
| `PendingChoicesBanner` | Faixa de pendências do construtor. |
| `NarrationBubble` | Mensagem do Brom (fonte narrativa, avatar). |
| `EventCard` | Cartões de rolagem, dano, cura, item, condição, XP, com "Desfazer". |
| `DiceRollSheet` | Rolagem: no app (animação curta) ou informar dado físico. |
| `QuickActionChips` | Sugestões de ação do Brom. |

## 6. Movimento

- Transições curtas (150–250 ms), padrão Material.
- Rolagem de d20: animação ≤ 800 ms, com opção de desligar ("reduzir movimento").
- Chama do Brom "pulsa" suavemente enquanto ele está gerando texto.

## 7. Tom de voz (UI)

- Português claro e amigável; termos de jogo segundo o [glossário](../glossario.md).
- Microtextos podem ter toques temáticos ("Nenhuma magia encontrada nos tomos…"), mas mensagens de erro são **diretas** e dizem como resolver.
