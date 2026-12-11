# 01 · Navegação e Fluxos

## 1. Mapa de navegação

As 6 áreas da ideia original foram organizadas em **5 destinos principais** (limite recomendado pelo Material Design para a barra inferior). **Magias** e **Itens** ficam juntos no **Compêndio**, e **Fontes** fica na aba **Início**.

| # | Aba | Ícone (sugestão) | Conteúdo |
|---|---|---|---|
| 1 | **Início** | `home` / lareira | Painel: fontes ativas, personagens recentes, campanha atual, "Continuar com Brom". Acesso a Fontes e Configurações. |
| 2 | **Personagens** | `person` / elmo | Lista, ficha, construtor, subida de nível, inventário. |
| 3 | **Compêndio** | `menu_book` | Abas internas: **Magias** · **Itens**. |
| 4 | **Campanhas** | `map` | Lista, detalhe, diário. |
| 5 | **Brom** | `local_fire_department` / chama | Aventuras com o Mestre IA. |

- **Celular:** `NavigationBar` inferior.
- **Tablet/Web largo (≥ 840 dp):** `NavigationRail` lateral + layout em dois painéis (lista | detalhe).

```mermaid
flowchart TD
    Root((App)) --> Inicio[Início]
    Root --> Pers[Personagens]
    Root --> Comp[Compêndio]
    Root --> Camp[Campanhas]
    Root --> Brom[Brom]

    Inicio --> Fontes[Fontes de Conteúdo]
    Inicio --> Config[Configurações]
    Config --> Chaves[Chaves de IA]
    Config --> Sobre[Sobre / Licenças]
    Config --> Backup[Backup e Restauração]
    Fontes --> ImportPack[Importar Pacote]
    Fontes --> MeuConteudo[Meu Conteúdo]

    Pers --> ListaPers[Lista] --> Ficha[Ficha]
    ListaPers --> Builder[Construtor]
    Ficha --> LevelUp[Subir de Nível]
    Ficha --> Inventario[Inventário]
    Ficha --> MagiasPers[Magias do Personagem]
    Ficha --> Exportar[Exportar PDF/MD/JSON]

    Comp --> ListaMagias[Magias] --> DetMagia[Detalhe da Magia]
    Comp --> ListaItens[Itens] --> DetItem[Detalhe do Item]
    ListaMagias --> NovaMagia[Nova Magia Personalizada]
    ListaItens --> NovoItem[Novo Item Personalizado]

    Camp --> ListaCamp[Lista] --> DetCamp[Campanha]
    DetCamp --> Diario[Diário de Sessões]
    DetCamp --> Registros[PNJs / Locais / Missões]

    Brom --> NovaAventura[Nova Aventura] --> SessaoZero[Sessão Zero] --> Mesa[Mesa do Brom]
    Brom --> Continuar[Continuar Aventura] --> Mesa
```

## 2. Rotas (go_router), proposta

```
/                              → Início
/onboarding                    → Boas-vindas (Entrar / Criar conta ou Continuar como convidado)
/sources                       → Fontes de conteúdo
/settings                      → Configurações
/settings/account              → Conta e sincronização (Supabase)
/settings/ai                   → Chaves e modelos de IA
/settings/backup               → Backup
/about                         → Sobre
/characters                    → Lista
/characters/new                → Construtor (rascunho novo)
/characters/:id                → Ficha
/characters/:id/level-up       → Subir de nível
/characters/:id/spells         → Magias do personagem
/characters/:id/inventory      → Inventário
/compendium/spells             → Lista de magias
/compendium/spells/:spellId    → Detalhe
/compendium/spells/new         → Nova magia personalizada
/compendium/items              → Lista de itens
/compendium/items/:itemId      → Detalhe
/compendium/items/new          → Novo item personalizado
/campaigns                     → Lista
/campaigns/:id                 → Detalhe
/campaigns/:id/sessions/:sid   → Sessão
/brom                          → Aventuras
/brom/new                      → Sessão Zero
/brom/:adventureId             → Mesa do Brom
```

Rotas com IDs devem funcionar como *deep links* na Web (atualizar a página não perde a tela).

## 3. Fluxos principais

### 3.1 Primeiro uso

```mermaid
flowchart LR
    A[Abrir app] --> B{Primeiro uso sem sessão?}
    B -- Sim --> C[Boas-vindas do Brom]
    C --> D{Entrar / Criar conta ou Convidado?}
    D -- Entrar / Criar conta --> E[Autentica no Supabase e sincroniza] --> G[Início]
    D -- Continuar como convidado --> F[Dados locais offline-first] --> G
    C -. Opcional .-> P[Importa pacote .brompack.json]
    B -- Não --> G
```

### 3.2 Criar personagem

```mermaid
flowchart LR
    R[Raça e Sub-raça] --> C[Classe]
    C --> SC{Subclasse no nível 1?}
    SC -- Sim --> S[Subclasse] --> A
    SC -- Não --> A[Atributos]
    A --> B[Antecedente]
    B --> P[Escolhas pendentes: perícias, idiomas, ferramentas]
    P --> E[Equipamento inicial ou Ouro]
    E --> M{Conjurador?}
    M -- Sim --> MG[Truques e Magias] --> D
    M -- Não --> D[Detalhes e Personalidade]
    D --> RV[Revisão] --> SV[Salvar]
```

- Barra de progresso com as etapas; é possível voltar a qualquer etapa.
- Um painel lateral (tablet/web) ou *bottom sheet* (celular) mostra a **ficha parcial ao vivo**.

### 3.3 Vincular magia a partir do Compêndio

```mermaid
sequenceDiagram
    actor J as Jogador
    participant C as Compêndio
    participant R as Motor de Regras
    participant F as Ficha
    J->>C: Abre "Bola de Fogo" e toca "Adicionar a personagem"
    C->>J: Lista personagens elegíveis (com motivo para inelegíveis)
    J->>C: Escolhe "Elara (Mago 5)"
    C->>R: canLearn(Elara, BolaDeFogo, classe=Mago)?
    R-->>C: OK (grimório: 7/∞; preparadas: 8/9)
    C->>F: Adiciona ao grimório (e pergunta se quer preparar)
    F-->>J: Confirmação + atalho para a ficha
```

### 3.4 Jogar com o Brom (one-shot)

```mermaid
sequenceDiagram
    actor J as Jogador
    participant UI as Mesa do Brom
    participant O as Orquestrador
    participant L as LLM (provedor do usuário)
    participant T as Ferramentas (motor de regras)
    J->>UI: Escolhe personagem + Sessão Zero
    UI->>O: Criar aventura
    O->>L: Gerar roteiro oculto (JSON)
    L-->>O: Roteiro
    O->>L: Narrar abertura
    L-->>UI: Narrativa (streaming)
    J->>UI: "Tento arrombar a porta"
    UI->>O: Ação do jogador
    O->>L: Contexto + ação
    L-->>O: tool: request_check(Atletismo, CD 15)
    O->>UI: Pede rolagem ao jogador
    J->>UI: Rola no app (ou informa dado físico): 17
    UI->>O: Resultado 17 + 3 = 20
    O->>T: Valida e registra
    O->>L: Resultado: sucesso
    L-->>UI: Narrativa da porta cedendo
```

## 4. Wireframes textuais

### 4.1 Ficha (celular)

```
┌──────────────────────────────────────┐
│ ← Elara Vento-Prata          ⋮ (exp.)│
│ Alta Elfa · Mago 5 · Sábio           │
│ ┌────┐┌────┐┌────┐┌────┐┌────┐┌────┐ │
│ │FOR ││DES ││CON ││INT ││SAB ││CAR │ │
│ │ 8  ││ 14 ││ 13 ││ 18 ││ 12 ││ 10 │ │
│ │ −1 ││ +2 ││ +1 ││ +4 ││ +1 ││ +0 │ │
│ └────┘└────┘└────┘└────┘└────┘└────┘ │
│ CA 12   PV 27/27   Inic +2   Desl 9 m│
│ [Combate][Perícias][Magias][Invent.][Notas] │
│ ──────────────────────────────────── │
│ Ataques                              │
│  Adaga        +5   1d4+2 perfurante  │
│  Raio de Fogo +7   2d10 ígneo        │
│ Espaços de Magia  1º ●●●●  2º ●●○  3º ●●│
│ [Descanso Curto] [Descanso Longo]    │
└──────────────────────────────────────┘
```

### 4.2 Mesa do Brom (celular)

```
┌──────────────────────────────────────┐
│ ← A Cripta do Lamento      PV 18/27 ▾│
│ ──────────────────────────────────── │
│ 🔥 Brom                              │
│ A porta range como um velho que se   │
│ recusa a acordar. Lá dentro, o cheiro│
│ de cera queimada...                  │
│                                      │
│ ┌ 🎲 Teste de Atletismo ───────────┐ │
│ │ d20 (17) + 3 = 20 · Sucesso       │ │
│ └───────────────────────────────────┘ │
│ ┌ 💔 Dano ──────────────────────────┐ │
│ │ −6 PV (cortante) · 18/27  [Desfazer]│
│ └───────────────────────────────────┘ │
│ ──────────────────────────────────── │
│ [Examinar o altar] [Chamar] [Atacar] │
│ ┌──────────────────────────────┐ ➤  │
│ │ O que você faz?               │     │
│ └──────────────────────────────┘ ✖X │
└──────────────────────────────────────┘
```

- `PV ▾` abre a ficha resumida em *bottom sheet* (ataques, magias, inventário).
- `✖X` = Carta X.

### 4.3 Compêndio · Magias

```
┌──────────────────────────────────────┐
│ Compêndio      [ Magias | Itens ]    │
│ 🔍 Buscar magia...                   │
│ [Círculo ▾][Escola ▾][Classe ▾][⚙ +] │
│ ──────────────────────────────────── │
│ Bola de Fogo        3º · Evocação    │
│   Feiticeiro, Mago          SRD      │
│ Mísseis Mágicos     1º · Evocação    │
│   Mago                      SRD      │
│ Lâmina Sombria      2º · Ilusão      │
│   Bruxo, Mago     🏷 Personalizada   │
│                              (+) Nova│
└──────────────────────────────────────┘
```

## 5. Padrões de interação

- **Breakdown ao toque:** qualquer número derivado abre explicação do cálculo.
- **Pendências:** chip amarelo "3 escolhas pendentes" na ficha/construtor.
- **Desfazer:** *snackbar* com "Desfazer" para ações destrutivas e eventos do Brom.
- **Selos:** `SRD`, `Pacote: <nome>`, `Personalizada`, `Modo livre`, `Conteúdo ausente`.
- **Estados vazios** com ilustração e chamada para ação (ex.: "Nenhum personagem. Que tal criar o primeiro?").
