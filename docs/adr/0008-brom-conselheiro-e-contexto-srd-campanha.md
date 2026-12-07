# 0008 · Brom Conselheiro com contexto de SRD, Ficha e Campanha (M6A / M6B)

- **Status:** Aceita
- **Data:** 2026-12-06

## Contexto

Originalmente, o marco **M6** previa entregar de uma só vez toda a infraestrutura de provedores IA (BYOK + streaming SSE), o catálogo de ferramentas determinísticas e o fluxo completo de aventura *one-shot* solo com combate e alterações de ficha.

Durante o refinamento do produto após a entrega de Campanhas (**M5**), surgiu um uso imediato e valioso para a mesa do grupo: permitir que o **Brom** também atue como **Conselheiro / Mentor**, respondendo a dúvidas dos jogadores com acesso direto aos dados do **SRD 5.1** (e pacotes ativos), à **ficha calculada do personagem** e aos dados da **campanha** (grupo, diário e registros), ajudando a usar melhor habilidades/magias e a planejar rotas de avanço ou multiclasse — sem alterar a ficha automaticamente.

## Decisão

1. **Dividir o M6 em duas entregas incrementais:**
   - **M6A · Infraestrutura de IA + Brom Conselheiro (somente leitura):** telas de chaves/modelos BYOK (`Groq`, `Hugging Face`, `Anthropic`), clientes HTTPS com streaming SSE, protocolo dual (*tool calling* nativo + fallback JSON), gerenciamento de orçamento de contexto, ferramentas determinísticas de consulta (*read-only*) e chat do Conselheiro com histórico salvo e atalhos a partir da Ficha e da Campanha.
   - **M6B · Brom One-shot (Mestre narrativo com mecânica):** reutiliza o núcleo validado do M6A e adiciona Sessão Zero, roteiro oculto, ferramentas de alteração de estado (`apply_damage`, `spend_spell_slot`, rolagens honestas, combate em teatro da mente), Carta X e exportação da crônica.

2. **Ferramentas determinísticas de consulta no M6A (`packages/brom_ai`):**
   - `lookup_srd`: busca offline no `ContentIndex` ativo (SRD 5.1 + pacotes importados + *Meu Conteúdo*).
   - `inspect_character`: consulta valores derivados pela regra pura em `dnd_rules` (`computeSheet`).
   - `inspect_campaign`: lê sinopse, personagens vinculados e cópias de referência do grupo (sinergia), sessões recentes e registros (PNJs, locais, missões, notas).
   - `preview_progression`: simula rotas de avanço nos próximos níveis e valida elegibilidade de multiclasse (`canMulticlass`) e magias (`eligibleSpellsForClass`) sem modificar o personagem salvo.

## Alternativas consideradas

- **Manter M6 monolítico:** atrasaria o uso da IA na mesa do grupo até que todo o motor de combate narrativo estivesse pronto.
- **Injetar toda a ficha, campanha e SRD em texto bruto no prompt:** desperdiçaria tokens em planos gratuitos (estourando o alvo de 6–8 mil tokens por turno) e aumentaria alucinações; ferramentas de consulta sob demanda mantêm o prompt enxuto e factual.

## Consequências

- Jogadores podem validar suas chaves gratuitas e receber orientação tática/de construção de personagem já no **M6A**.
- O **M6B** herda provedores testados, parser dual e `ContextBuilder` já em produção, reduzindo risco.
- O Conselheiro permanece 100% **somente leitura**: qualquer subida de nível ou edição continua passando pelas telas determinísticas do construtor/ficha.
