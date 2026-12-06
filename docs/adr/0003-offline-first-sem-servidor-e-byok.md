# 0003 · Arquitetura offline-first, sem servidor, e IA via chave própria (BYOK)

- **Status:** Aceita
- **Data:** 2026-12-05

## Contexto

O aplicativo é para uso pessoal entre o autor e seus jogadores, sem intenção comercial ou infraestrutura de servidor mantida em nuvem. Os jogadores utilizarão provedores de IA com planos gratuitos ou chaves próprias (Groq, Hugging Face, Anthropic).

## Decisão

1. Construir o app **100% offline-first e sem backend próprio** (`RNF-DAT-001`, `RNF-DAT-002`): personagens, campanhas, conteúdo e aventuras do Brom ficam no dispositivo via **Drift**; compartilhamento entre jogadores ocorre via exportação/importação de arquivos (JSON, Markdown, PDF e backup completo).
2. Integrar o Mestre IA no modelo **BYOK (Bring Your Own Key)**: cada usuário gera e cadastra sua própria chave de API nas Configurações, armazenada via `flutter_secure_storage` (`RNF-SEG-001`), e o app se comunica diretamente via HTTPS com **Groq**, **Hugging Face** ou **Anthropic**.

## Alternativas consideradas

- **Backend/proxy (Supabase, Cloudflare Workers):** protegeria melhor chaves na Web e sincronizaria campanhas automaticamente, mas exigiria hospedagem, contas, manutenção e custos contínuos fora do objetivo atual.

## Consequências

- **Segurança na Web:** no navegador, nenhuma chave armazenada localmente tem o mesmo nível de isolamento do Android Keystore; o app deve informar isso claramente ao usuário e nunca incluir chaves em backups (`RNF-SEG-002`).
- **CORS na Web:** chamadas diretas do navegador dependem da política CORS de cada provedor (ex.: Anthropic exige `anthropic-dangerous-direct-browser-access: true`; Groq e Hugging Face Router precisam ser validados no *spike* do **M0**).
- **Perda de dados na Web:** limpar dados do navegador apaga o armazenamento local; por isso o app implementa backup completo e lembrete periódico (`RF-EXP-006`, `RF-EXP-007`).
