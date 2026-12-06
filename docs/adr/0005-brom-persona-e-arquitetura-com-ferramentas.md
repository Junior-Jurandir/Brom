# 0005 · Persona do Brom e princípio "a IA narra; o app decide"

- **Status:** Aceita
- **Data:** 2026-12-05

## Contexto

O mestre com IA é inspirado no personagem Brom da saga *A Herança*. Modelos de linguagem, especialmente gratuitos, tendem a errar contas de D&D, alucinar magias/monstros, "roubar" dados ou esquecer o estado real da ficha em sessões longas.

## Decisão

1. **Persona:** usar "Brom" como nome do projeto/mestre (uso pessoal sem fins comerciais) com a persona original **Brom Cinzamanto, o Guardião das Histórias** — velho contador de histórias acolhedor e experiente, sem referências literais a obras protegidas.
2. **Escopo inicial:** sessões **solo** (1 jogador, 1 personagem, com opção de companheiro PNJ nos níveis iniciais).
3. **Separação de responsabilidades:** a IA gera narrativa, ritmo e interpretação; **toda rolagem, consulta de regra/monstro e alteração na ficha passa por ferramentas determinísticas** executadas pelo app com `dnd_rules` e `ContentIndex` (`AGENTS.md`, regra 4).
4. **Protocolo dual:** suportar *tool calling* nativo e um protocolo alternativo em JSON estruturado (`RNF-IA-004`) para modelos gratuitos sem *tool calling* confiável, mantendo orçamento de contexto enxuto (6–8k tokens por turno).

## Alternativas consideradas

- **Deixar o LLM controlar a ficha e os dados por texto livre:** quebra rapidamente a coerência mecânica e impede integração confiável com a ficha do app.

## Consequências

- Cada alteração aplicada pelo Brom gera um `EventCard` transparente com suporte a **Desfazer** (`RF-BRM-008`).
- Rolagens do jogador permitem escolher entre rolar no app ou informar um dado físico na mesa (`RF-BRM-005`).
- O pacote `packages/brom_ai` pode ser testado de ponta a ponta sem internet com `FakeLlmProvider`.
