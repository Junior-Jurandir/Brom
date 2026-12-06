# 0004 · Motor de regras determinístico em pacote Dart puro e persistência de escolhas

- **Status:** Aceita
- **Data:** 2026-12-05

## Contexto

Fichas de D&D 5e têm muitos valores interdependentes (CA, PV com alteração retroativa de Constituição, espaços de magia em multiclasse, sintonização, carga). Guardar valores derivados no banco gera dessincronização quando o personagem sobe de nível, equipa um item ou uma regra é corrigida.

## Decisão

1. Isolar todo o cálculo e validação de regras em **`packages/dnd_rules`**, um pacote **Dart puro** (sem Flutter, sem I/O e com RNG injetável `DiceRoller`).
2. Persistir apenas **escolhas do jogador** (raça, níveis por classe, atributos base, escolhas de perícias/ASI/talentos, magias conhecidas/preparadas) e **estado mutável em jogo** (PV atuais, espaços gastos, inventário, condições).
3. Recalcular todos os valores derivados sob demanda via `computeSheet(character, content)`, devolvendo também o `Breakdown` de cada parcela (`RF-PER-003`).

## Alternativas consideradas

- **Persistir ficha pré-calculada e atualizar campo a campo na UI:** frágil em multiclasse, itens mágicos e efeitos retroativos (ex.: aumentar CON no nível 4).

## Consequências

- O motor é compartilhado diretamente entre a ficha na UI, o construtor de personagem, os exportadores (PDF/Markdown) e o pacote `packages/brom_ai`.
- Testes unitários rápidos e determinísticos em `dart test`, com meta de cobertura ≥ 90% (`RNF-QLD-002`).
- Exige que toda característica com impacto numérico seja modelada declarativamente nos dados de conteúdo (`effects` e `advancements`).
