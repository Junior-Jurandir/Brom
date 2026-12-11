# Registros de Decisão Arquitetural (ADRs)

Este diretório registra as decisões técnicas e de produto importantes do projeto **Brom**, seus motivos e suas consequências.

## Ciclo de vida

- **Proposta:** em discussão.
- **Aceita:** decisão em vigor.
- **Substituída:** superada por um ADR posterior (sempre referenciando o novo número).

## Índice

| ID | Título | Status | Data |
|---|---|---|---|
| [0001](0001-flutter-android-e-web.md) | Flutter multiplataforma com foco em Android e Web (PWA) | Aceita | 2026-12-05 |
| [0002](0002-regras-srd-51-e-pacotes-de-conteudo.md) | Regras D&D 5e SRD 5.1 embutidas e pacotes de conteúdo JSON | Aceita | 2026-12-05 |
| [0003](0003-offline-first-sem-servidor-e-byok.md) | Arquitetura offline-first, sem servidor, e IA via chave própria (BYOK) | Aceita | 2026-12-05 |
| [0004](0004-motor-de-regras-em-pacote-dart-puro.md) | Motor de regras determinístico em pacote Dart puro e persistência de escolhas | Aceita | 2026-12-05 |
| [0005](0005-brom-persona-e-arquitetura-com-ferramentas.md) | Persona do Brom e princípio "a IA narra; o app decide" | Aceita | 2026-12-05 |
| [0006](0006-exportacao-pdf-layout-proprio.md) | Exportação de ficha em PDF com layout próprio de 3 páginas | Aceita | 2026-12-05 |
| [0007](0007-spikes-m0-web-cors-drift-pdf.md) | Resultados dos spikes do M0 (Web CORS, Secure Storage, Drift WASM e PDF) | Aceita | 2026-12-06 |
| [0008](0008-brom-conselheiro-e-contexto-srd-campanha.md) | Brom Conselheiro com contexto de SRD, Ficha e Campanha (M6A / M6B) | Aceita | 2026-12-06 |
| [0009](0009-supabase-postgres-auth-rls.md) | Persistência em nuvem opcional com Supabase Postgres, Auth e RLS | Aceita | 2026-12-07 |

---

## Modelo de novo ADR

```markdown
# NNNN · Título curto da decisão

- **Status:** Proposta | Aceita | Substituída por [NNNN](...)
- **Data:** YYYY-MM-DD

## Contexto
Qual problema ou restrição motivou a decisão.

## Decisão
O que foi decidido de forma objetiva.

## Alternativas consideradas
- Opção A — prós e contras.
- Opção B — prós e contras.

## Consequências
O que muda no código, na UX, nos riscos e nos testes.
```
