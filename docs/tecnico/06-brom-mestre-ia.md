# 06 · Brom, Mestre de RPG com IA

Este documento especifica o pacote **`packages/brom_ai`** e o funcionamento do Brom com IA (**M6A** para infraestrutura BYOK + **Conselheiro** somente leitura; **M6B** para *one-shots* solo; **M7** para campanhas longas). Ver [ADR 0008](../adr/0008-brom-conselheiro-e-contexto-srd-campanha.md).

---

## 1. Persona: Brom Cinzamanto, o Guardião das Histórias

> **Decisão ([ADR 0005](../adr/0005-brom-persona-e-arquitetura-com-ferramentas.md)):** *Brom* é um personagem **original** inspirado no arquétipo do velho contador de histórias — sábio, bem-humorado, paciente com novatos e implacável quando o perigo é real — sem reproduzir nomes, lugares ou trama de obras protegidas.

### Diretrizes de narração (System Prompt)

- **Idioma e terminologia:** português do Brasil, usando rigorosamente os termos do [glossário](../glossario.md) (*Salvaguarda*, *Círculo*, *Classe de Armadura*, *Pontos de Vida*).
- **Voz:** segunda pessoa do singular (*"Você empurra a porta de carvalho..."*), clima de taverna à luz de lareira, sensorial sem ser prolixo (**2 a 4 parágrafos curtos por turno**).
- **Autonomia do jogador:** nunca descreve ações, falas ou decisões que o jogador não tomou; termina o turno devolvendo o controle (*"O que você faz?"*).
- **Justiça e clareza:** consequências coerentes; nunca pune sem sinalização prévia (*telegraphing*) e nunca altera números da ficha apenas na narrativa.
- **Segurança de mesa (`RF-BRM-002`, `RF-BRM-009`):** respeita integralmente *linhas* (proibições absolutas) e *véus* (fade to black) definidos na Sessão Zero. Ao acionar a **Carta X**, interrompe a linha narrativa atual sem questionar e redireciona a cena.

---

## 2. Princípio arquitetural: "A IA narra; o app decide"

O LLM **nunca** calcula CA, bônus, resultados de dados, dano ou estado da ficha (`AGENTS.md`, regra 4; `RNF-IA-006`). Toda mecânica passa pelo orquestrador e por ferramentas determinísticas apoiadas em `packages/dnd_rules` e no `ContentIndex`.

```mermaid
flowchart TD
    IN["Entrada do jogador"] --> CTX["ContextBuilder<br/>(orçamento 6-8k tokens)"]
    CTX --> LLM["LlmProvider<br/>(Groq / Hugging Face / Anthropic)"]
    LLM --> PARSE["Parser<br/>(Tool Calls nativas ou JSON fallback)"]
    PARSE --> VAL["Validador + Guardrails"]
    VAL -- "request_check / request_save" --> ROLL["DiceRollSheet<br/>(App ou Dado Físico)"]
    ROLL --> RES["Resultado validado"]
    VAL -- "apply_damage / give_item / lookup_srd..." --> EXEC["Executa em dnd_rules<br/>+ EventCards (Desfazer)"]
    EXEC --> RES
    RES -- "Se houve tool calls pendentes" --> LLM
    VAL -- "Narração + sugestões" --> UI["Stream para Mesa do Brom"]
```

---

## 3. Catálogo de ferramentas (*Tools*) determinísticas

| Ferramenta | Parâmetros principais | Efeito no app |
|---|---|---|
| `request_player_check` | `ability`, `skill?`, `dc`, `reason`, `advantage?` | Pausa o turno e abre o `DiceRollSheet` para o jogador (rolar no app ou informar dado físico, `RF-BRM-005`). |
| `request_saving_throw` | `ability`, `dc`, `reason`, `onFailSummary?` | Idem para **Salvaguarda**. |
| `roll_npc` | `formula`, `label`, `modifier?`, `targetAc?` | App rola via `DiceRoller` para PNJ/monstro e exibe o resultado transparente. |
| `apply_damage` | `amount`, `damageType`, `source` | Chama `dnd_rules.applyDamage` na ficha real; gera `EventCard` com botão *Desfazer*. |
| `apply_healing` | `amount`, `source` | Chama `dnd_rules.applyHealing`. |
| `spend_spell_slot` | `level`, `isPact?`, `spellName?` | Verifica disponibilidade e gasta espaço de magia na ficha. |
| `use_resource` | `resourceId`, `amount` | Gasta recurso de classe/raça (ex.: *Fúria*, *Ki*). |
| `give_item` | `itemRef?`, `customName?`, `qty`, `notes?` | Adiciona item do `ContentIndex` (ou item temporário/personalizado) ao inventário. |
| `remove_item` | `inventoryEntryId`, `qty` | Remove ou reduz quantidade no inventário. |
| `modify_currency` | `cp`, `sp`, `ep`, `gp`, `pp` (deltas) | Soma ou subtrai moedas (impede saldo negativo). |
| `apply_condition` / `remove_condition` | `condition`, `duration?` | Atualiza condições na ficha. |
| `take_rest` | `type: short | long` | Aplica regras de descanso (no curto, pergunta quais Dados de Vida gastar). |
| `award_xp` | `amount`, `reason` | Soma XP na ficha (e avisa se atingiu novo nível). |
| `lookup_srd` | `type: spell \| item \| class \| race \| subclass \| background`, `query` | Consulta offline no `ContentIndex` ativo para evitar alucinações de regras, magias, itens e classes (**M6A**). |
| `inspect_character` | `section: overview \| combat \| spells \| inventory \| progression` | Lê valores calculados em `dnd_rules` da ficha vinculada (**M6A**, somente leitura). |
| `inspect_campaign` | `section: overview \| party \| sessions \| notes`, `query?` | Lê sinopse, grupo (incluindo fichas de referência), diário e registros da campanha (**M6A**, somente leitura). |
| `preview_progression` | `targetClassId`, `levelsAhead?` | Simula rotas de avanço (1–3 níveis), pré-requisitos de multiclasse (`canMulticlass`) e magias elegíveis (`eligibleSpellsForClass`) sem editar a ficha (**M6A**). |
| `combat_start` | `enemies: [{monsterRef, name, count}]` | Inicia combate simplificado (teatro da mente), rola iniciativa e cria barra de turnos (`RF-BRM-007`). |
| `combat_next_turn` / `combat_damage_enemy` / `combat_end` | `enemyId?`, `amount?` | Avança turnos, controla PV de inimigos e encerra o encontro. |
| `advance_scene` | `sceneId`, `summary` | Atualiza o estado do roteiro oculto (`worldState`). |
| `record_memory` | `kind`, `title`, `body`, `keywords[]` | Registra fato relevante (PNJ, local, missão, pista) na memória da aventura. |
| `suggest_actions` | `options[]` (2–4 textos curtos) | Exibe *chips* de ação rápida na barra do jogador. |

### 3.1 Guardrails de validação (`RNF-IA-006`)

Antes de executar qualquer ferramenta:
- **Anti-invento:** `spend_spell_slot` falha com mensagem de erro devolvida ao modelo se o jogador não tiver espaço disponível naquele círculo.
- **Teto de sanidade:** se `apply_damage` exceder `2 × hpMax` fora de combate ou tentar aplicar dano negativo, exige confirmação ou destaca claramente no `EventCard` com *Desfazer* (`RF-BRM-008`).
- **Referências:** `give_item` com `itemRef` inexistente faz busca aproximada no `ContentIndex` ou cria entrada marcada como item narrativo/personalizado.
- **Limite de loop:** máximo de **4 rodadas** de *tool calls* internas por turno do jogador para evitar loops infinitos em modelos menores.

---

## 4. Provedores de IA (BYOK, sem servidor, `RF-CFG-001`–`003`)

Cada jogador insere sua própria chave nas Configurações, armazenada com `flutter_secure_storage` (`RNF-SEG-001`). As requisições saem via HTTPS **direto do dispositivo** para o provedor escolhido (`RNF-SEG-003`).

```dart
abstract interface class LlmProvider {
  String get id; // 'groq' | 'huggingface' | 'anthropic'
  Stream<LlmStreamEvent> streamTurn(LlmRequest request);
  Future<LlmResponse> generateJson(LlmRequest request);
  Future<ConnectionCheck> testConnection(String apiKey, String model);
  List<RecommendedModel> get recommendedModels;
}
```

| Provedor | Implementação | Base URL | Notas de integração e Web (CORS) |
|---|---|---|---|
| **Groq** | `OpenAiCompatibleProvider` | `https://api.groq.com/openai/v1` | Tier gratuito rápido (modelos configuráveis pelo usuário, ex.: família Llama/Qwen). Validar suporte a CORS no navegador no **spike M0**. |
| **Hugging Face** | `OpenAiCompatibleProvider` | `https://router.huggingface.co/v1` | Roteador unificado OpenAI-compatível. Validar CORS no **spike M0**. |
| **Anthropic** | `AnthropicProvider` | `https://api.anthropic.com/v1/messages` | API Messages (SSE próprio). Na Web, exige o header `anthropic-dangerous-direct-browser-access: true` (documentar aviso de risco de chave no navegador). |

### 4.1 Tratamento de limites e erros (`RNF-IA-003`)

- **HTTP 429 (Rate Limit):** *backoff* exponencial automático (até 2 tentativas: 2 s, 5 s); se persistir, mensagem amigável sugerindo aguardar ou trocar de modelo na tela de Configurações.
- **HTTP 401/403:** chave inválida ou sem permissão — atalho direto para *Configurações → Chaves de IA*.
- **Consumo de tokens (`RF-BRM-013`):** exibir contador acumulado da sessão (entrada/saída reportados pela API ou estimados por `chars / 4`) e alertar quando estiver próximo de limites típicos de planos gratuitos.

---

## 5. Protocolo dual para modelos gratuitos (`RNF-IA-004`)

Nem todo modelo gratuito disponível no Groq ou Hugging Face executa *tool calling* nativo com confiabilidade. Por isso, `packages/brom_ai` suporta dois modos configuráveis por modelo:

1. **Modo Nativo (*Native Tool Calling*):** usa o campo `tools` / `tool_choice` da API (padrão para Anthropic e modelos compatíveis).
2. **Modo JSON Estruturado (*Fallback*):** o *system prompt* instrui o modelo a responder em um único bloco JSON delimitado:
   ```jsonc
   {
     "narration": "Texto narrativo exibido em streaming progressivo (extraindo o campo conforme chega)...",
     "actions": [
       { "tool": "request_player_check", "args": { "ability": "str", "skill": "athletics", "dc": 15, "reason": "Arrombar a porta" } }
     ],
     "suggestions": ["Investigar o altar", "Recuar para o corredor"]
   }
   ```
   - Um parser tolerante extrai JSON mesmo se vier cercado por markdown (` ```json `).
   - Se vier malformado, o orquestrador faz **1 tentativa automática de reparo** pedindo apenas JSON válido; se falhar novamente, exibe a narração limpa sem aplicar alterações de estado.

---

## 6. Ciclo de vida: Conselheiro (M6A), One-shot (M6B) e Campanha (M7)

### 6.0 Modo Conselheiro (M6A, `RF-BRM-015`–`018`)

- **Somente leitura:** o Brom pode responder dúvidas de regras no SRD 5.1 (e pacotes ativos), sugerir táticas com base nos recursos/magias/itens da ficha, analisar sinergia com o grupo da campanha (inclusive fichas de referência) e comparar rotas de avanço/multiclasse usando `preview_progression`, sem alterar ficha ou campanha.
- Pode ser aberto diretamente pela aba **Brom** ou pelos atalhos *"Pedir dica ao Brom"* na Ficha e na Campanha, mantendo histórico salvo por consulta.

### 6.1 One-shot (M6B)

1. **Seleção de personagem** (`RF-BRM-001`): o jogador escolhe um personagem local (nível 1–20). Se nível 1–2 solo, o Brom oferece incluir um **companheiro PNJ** simples (`RF-BRM-012`) para equilibrar encontros.
2. **Sessão Zero (`RF-BRM-002`):** tom (*heroico, sombrio, cômico, investigativo*), duração (*curta ~30 min / média ~1 h / longa ~2 h*), tema opcional do jogador, *linhas* e *véus*.
3. **Geração do Roteiro Oculto (`Blueprint`, `RF-BRM-003`):** chamada `generateJson` produz uma estrutura oculta do jogador com: premissa, gancho inicial, **3 a 5 cenas** (social, exploração, combate), PNJs com motivação, encontros usando monstros do **SRD 5.1** dimensionados pelo ND para o personagem, pistas e recompensas.
4. **Loop de jogo:** turnos com *streaming*, `DiceRollSheet`, `EventCards` e combate em teatro da mente (`RF-BRM-007`).
5. **Encerramento (`RF-BRM-011`):** resumo da aventura, aplicação final de XP/itens e opção de exportar a crônica em Markdown (`RF-EXP-008`).

### 6.2 Orçamento de contexto (`RNF-IA-002`)

Para caber com folga em planos gratuitos (**alvo de 6.000 a 8.000 tokens de entrada por turno**), o `ContextBuilder` monta o prompt nesta ordem de prioridade:

| Bloco | Orçamento aproximado | Regra de corte |
|---|---:|---|
| 1. System prompt (persona + regras + tools) | ~900 tokens | Fixo e enxuto |
| 2. Resumo da ficha atual (gerado por `dnd_rules`) | ~400 tokens | Apenas valores relevantes em jogo (PV, CA, ataques, espaços, perícias principais, itens-chave) |
| 3. Roteiro oculto (apenas cena atual + próxima + PNJs da cena) | ~600 tokens | Cenas passadas/distantes ficam fora |
| 4. Estado do combate ativo (se houver) | ~250 tokens | Omitido fora de combate |
| 5. Memória relevante (`MemoryEntry`, M7) | ~800 tokens | Top-$K$ selecionadas por correspondência de palavras-chave/entidades |
| 6. Resumo acumulado da sessão | ~600 tokens | Atualizado incrementalmente a cada ~10 turnos |
| 7. Janela deslizante dos últimos turnos | ~2.500 tokens | Últimos 8–12 turnos completos; os mais antigos viram resumo |

### 6.3 Memória de longo prazo em Campanhas (M7, `RF-BRM-020`–`023`)

- A campanha do Brom é registrada também na aba **Campanhas** (`RF-CAM-007`).
- Ao encerrar cada sessão, o Brom gera uma entrada `chronicle` (resumo da sessão para o diário) e atualiza entradas `MemoryEntry` (`npc`, `location`, `faction`, `quest`, `fact`) com `keywords[]`.
- **Recuperação offline e determinística:** antes de cada turno, o `MemoryManager` extrai termos da fala do jogador e da cena atual, ranqueia `MemoryEntry` por pontuação de palavras-chave + recência (`sessionIndex`) e injeta apenas o top-$K$ no bloco 5 — sem precisar de banco vetorial nem API de embeddings.
- O jogador pode inspecionar e editar livremente qualquer `MemoryEntry` na tela da campanha (`RF-BRM-022`).

---

## 7. Estratégia de testes (`packages/brom_ai`)

- Implementar um `FakeLlmProvider` determinístico (baseado em scripts de resposta configuráveis) para testar sem rede nem gasto de tokens:
  - fluxo completo de turno com `request_player_check` → resposta do dado → `apply_damage` → *Desfazer*;
  - combate (iniciativa, turnos, dano em inimigo, fim do combate);
  - acionamento da **Carta X**;
  - fallback de JSON malformado (reparo em 1 tentativa);
  - tratamento de erro HTTP 429 e 401;
  - respeito ao orçamento máximo de tokens no `ContextBuilder`.
