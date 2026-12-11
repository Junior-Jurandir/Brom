# Brom 🔥

> *"Puxe uma cadeira, viajante. A lareira ainda tem brasas, e eu ainda tenho histórias."*
> — Brom Cinzamanto, o Guardião das Histórias

**Brom** é um aplicativo multiplataforma (Android + Web) em Flutter para jogadores de **D&D 5e (SRD 5.1)**, de uso pessoal entre amigos. Ele reúne:

| Módulo | Resumo |
|---|---|
| **Início / Fontes** | Escolha das fontes de conteúdo: SRD 5.1 (embutido) + pacotes de conteúdo importados (JSON). |
| **Personagens** | Construtor guiado seguindo as regras do SRD 5.1, subida de nível, multiclasse, ficha calculada automaticamente. Exportação em PDF, Markdown e JSON. |
| **Compêndio** | Biblioteca de **magias** e **itens** em pt-BR, com busca, filtros e conteúdo personalizado (tag *Personalizada*). |
| **Campanhas** | Registro das campanhas, personagens vinculados, diário de sessões, PNJs e missões. |
| **Brom (Mestre IA)** | Mestre de RPG com IA para one-shots solo e, futuramente, campanhas inteiras. Cada jogador usa sua própria chave de API (Groq, Hugging Face ou Anthropic). |

O app é **offline-first com sincronização opcional em nuvem (Supabase Postgres + Auth + RLS)**: todos os dados ficam salvos localmente no dispositivo (Drift SQLite/WASM) e, quando o jogador entra com sua conta, são sincronizados entre dispositivos mantendo suas **chaves BYOK de IA exclusivamente locais** (`flutter_secure_storage`).

---

## 📚 Documentação

| Área | Documento |
|---|---|
| Agentes de IA | [AGENTS.md](AGENTS.md): **leia antes de escrever código** |
| Produto | [Visão do produto](docs/produto/01-visao-do-produto.md) · [Requisitos funcionais](docs/produto/02-requisitos-funcionais.md) · [Requisitos não funcionais](docs/produto/03-requisitos-nao-funcionais.md) · [Roadmap](docs/produto/04-roadmap.md) |
| UX | [Navegação e fluxos](docs/ux/01-navegacao-e-fluxos.md) · [Identidade visual](docs/ux/02-identidade-visual.md) |
| Técnico | [Arquitetura](docs/tecnico/01-arquitetura.md) · [Modelo de dados](docs/tecnico/02-modelo-de-dados.md) · [Motor de regras 5e](docs/tecnico/03-motor-de-regras-5e.md) · [Pacotes de conteúdo](docs/tecnico/04-pacotes-de-conteudo.md) · [Exportação/Importação](docs/tecnico/05-exportacao-importacao.md) · [Brom — Mestre IA](docs/tecnico/06-brom-mestre-ia.md) · [Convenções e qualidade](docs/tecnico/07-convencoes-e-qualidade.md) |
| Decisões | [ADRs](docs/adr/README.md) |
| Referência | [Glossário pt-BR ↔ EN](docs/glossario.md) |

## 📁 Referências (`referencias/`)

| Arquivo | Uso |
|---|---|
| `SRD_CC_v5.1.pdf` | System Reference Document 5.1 (CC-BY-4.0). Fonte de verdade das regras. |
| `decito-dnd5e-pt-br/` | Módulo de tradução pt-BR do Foundry VTT (Babele), usado com permissão. Fonte dos **nomes e descrições em pt-BR**. Apenas os arquivos **sem** sufixo `24` (regras 2014/SRD 5.1) são usados. |

## 🚦 Status

**Fase atual:** M7 (Brom Campanhas) + sincronização opcional em nuvem via **Supabase (Postgres + Auth + RLS)** implementados — marcos planejados M0–M7 entregues. Ver [Roadmap](docs/produto/04-roadmap.md) e [ADR 0009](docs/adr/0009-supabase-postgres-auth-rls.md).

## ⚖️ Licença e atribuição

Este projeto usa material do *System Reference Document 5.1* ("SRD 5.1") da Wizards of the Coast LLC, disponível em https://dnd.wizards.com/resources/systems-reference-document. O SRD 5.1 é licenciado sob a Creative Commons Attribution 4.0 International License (https://creativecommons.org/licenses/by/4.0/legalcode).

Traduções pt-BR baseadas no módulo [decito/dnd5e-pt-br](https://github.com/decito/dnd5e-pt-br) (autores: decito, java3040, MagelaCE).

O app **não contém** conteúdo de livros protegidos (Livro do Jogador, Xanathar, Tasha etc.). Conteúdos adicionais entram apenas via pacotes importados pelo próprio usuário.

*"Brom" é usado aqui como nome de projeto, sem fins comerciais. A persona do mestre é um personagem original apenas inspirado no arquétipo do velho contador de histórias.*
