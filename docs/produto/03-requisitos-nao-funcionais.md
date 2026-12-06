# 03 · Requisitos Não Funcionais

IDs: `RNF-<ÁREA>-<NNN>`.

## 1. Plataforma

| ID | Requisito |
|---|---|
| RNF-PLT-001 | Plataformas-alvo: **Android** (API 24+ / Android 7.0+, a confirmar no M0) e **Web** (Chrome, Edge e Firefox atuais; Safari em melhor esforço). |
| RNF-PLT-002 | A Web deve ser instalável como **PWA** e funcionar offline após o primeiro carregamento. |
| RNF-PLT-003 | Layout responsivo: celular (retrato), tablet e desktop (navegador largo, com *NavigationRail*). |
| RNF-PLT-004 | Distribuição: APK assinado compartilhado diretamente com o grupo; Web hospedada como site estático (ex.: GitHub Pages, Netlify ou Firebase Hosting, só arquivos estáticos e sem backend). |

## 2. Offline e dados

| ID | Requisito |
|---|---|
| RNF-DAT-001 | **Offline-first:** todas as funções, exceto o Brom, funcionam sem internet. |
| RNF-DAT-002 | **Sem servidor próprio.** Dados ficam no dispositivo (SQLite no Android; SQLite-WASM/IndexedDB/OPFS na Web). |
| RNF-DAT-003 | Conteúdo SRD embutido como *asset* versionado; atualizações de conteúdo chegam com novas versões do app. |
| RNF-DAT-004 | Migrações de banco e de schema JSON automáticas e testadas; nunca perder dados do usuário em atualização. |
| RNF-DAT-005 | Backup/restauração completos por arquivo (ver RF-EXP-006). |

## 3. Desempenho

| ID | Requisito |
|---|---|
| RNF-PER-001 | Abertura a frio ≤ 3 s em aparelho Android intermediário; Web ≤ 5 s no primeiro carregamento em 4G, ≤ 2 s com cache. |
| RNF-PER-002 | Busca no compêndio responde em ≤ 100 ms para ~1.500 entradas. |
| RNF-PER-003 | Recalcular a ficha completa ≤ 16 ms (um quadro), sem travar a UI. |
| RNF-PER-004 | Geração de PDF ≤ 3 s. |
| RNF-PER-005 | Brom: primeiro token visível em ≤ 3 s (dependente do provedor); UI nunca bloqueia durante a geração. |

## 4. Segurança e privacidade

| ID | Requisito |
|---|---|
| RNF-SEG-001 | Chaves de API armazenadas com `flutter_secure_storage` (Android Keystore; na Web, WebCrypto + armazenamento local, com aviso de que a proteção é menor). |
| RNF-SEG-002 | Chaves nunca aparecem em logs, backups, exportações ou mensagens de erro. |
| RNF-SEG-003 | Chamadas de IA vão **direto** do app ao provedor escolhido, via HTTPS. Nenhum outro destino de rede. |
| RNF-SEG-004 | Antes do primeiro uso do Brom, informar o que é enviado ao provedor (texto da aventura, resumo da ficha) e linkar a política dele. |
| RNF-SEG-005 | Sem analytics, telemetria ou rastreamento. |
| RNF-SEG-006 | Validação rigorosa de arquivos importados (tamanho máximo, schema, sanitização de HTML/Markdown). |

## 5. Acessibilidade e usabilidade

| ID | Requisito |
|---|---|
| RNF-ACE-001 | Contraste mínimo WCAG AA nos dois temas. |
| RNF-ACE-002 | Suporte a escala de fonte do sistema até 200% sem quebrar layouts críticos. |
| RNF-ACE-003 | Rótulos semânticos para TalkBack/leitores de tela em controles e valores da ficha. |
| RNF-ACE-004 | Áreas de toque ≥ 48 dp. |
| RNF-ACE-005 | Nenhuma informação transmitida só por cor (ex.: magias de concentração têm ícone e texto). |

## 6. Internacionalização

| ID | Requisito |
|---|---|
| RNF-I18N-001 | Idioma da UI: **pt-BR**. Estrutura ARB pronta para outros idiomas no futuro. |
| RNF-I18N-002 | Conteúdo de jogo guarda nome em inglês (chave estável) e textos localizados por idioma. |
| RNF-I18N-003 | Números e moedas no formato pt-BR (vírgula decimal). Distâncias padrão em metros (5 ft = 1,5 m) e pesos em kg (1 lb ≈ 0,5 kg), com opção imperial. |

## 7. IA (Brom)

| ID | Requisito |
|---|---|
| RNF-IA-001 | Suporte a múltiplos provedores via interface única (`LlmProvider`): Anthropic (API Messages) e OpenAI-compatível (Groq, Hugging Face Router). |
| RNF-IA-002 | Orçamento de contexto por chamada configurável; padrão pensado para planos gratuitos (≈ 6–8 mil tokens de entrada). |
| RNF-IA-003 | Tratamento de limites de taxa (HTTP 429): espera com *backoff* exponencial, mensagem amigável e opção de trocar de modelo. |
| RNF-IA-004 | Funcionar com modelos **sem** suporte confiável a *tool calling* (protocolo de resposta em JSON como alternativa). |
| RNF-IA-005 | Chamadas a partir do navegador devem funcionar (CORS): validar por provedor no *spike* do M0. |
| RNF-IA-006 | Toda resposta da IA que altera estado é validada pelo app antes de ser aplicada. |

## 8. Qualidade e manutenção

| ID | Requisito |
|---|---|
| RNF-QLD-001 | `flutter analyze` sem warnings; formatação `dart format`. |
| RNF-QLD-002 | Cobertura de testes do motor de regras ≥ 90% das linhas. |
| RNF-QLD-003 | Pipeline de conteúdo reprodutível: mesmo input gera assets idênticos. |
| RNF-QLD-004 | Documentação atualizada no mesmo commit da mudança (ver AGENTS.md). |
