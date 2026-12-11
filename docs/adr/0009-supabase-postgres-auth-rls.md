# 0009 · Persistência em nuvem opcional com Supabase Postgres, Auth e RLS

- **Status:** Aceita (complementa e evolui [0003](0003-offline-first-sem-servidor-e-byok.md))
- **Data:** 2026-12-07

## Contexto

Com a introdução do Brom (Conselheiro, One-Shots e Campanhas com memória longa em `M6A`/`M6B`/`M7`), surgiu a necessidade de manter **persistência durável entre dispositivos** (Android e Web) e preservar o histórico estruturado da mesa e das memórias em **Postgres**, sem perder o funcionamento **offline-first** nem expor chaves BYOK de provedores de IA.

Ao mesmo tempo, em arquitetura multiusuário sobre um projeto Supabase gerenciado diretamente pelo cliente Flutter (`supabase_flutter`), o isolamento estrito entre contas precisa ser garantido no próprio banco de dados.

## Decisão

1. **Modelo híbrido local-first + sincronização bidirecional:**
   - O **Drift (SQLite / WASM na Web)** continua sendo o banco primário de leitura e escrita imediata (offline-first).
   - Quando o usuário entra com **e-mail e senha** via **Supabase Auth**, o aplicativo executa sincronização bidirecional *last-write-wins* (`updated_at` em UTC) com **Supabase Postgres**, incluindo exclusões propagadas via *tombstones* (`sync_tombstones` local no Drift v8 e `deleted_at` nas tabelas Postgres).
   - O uso como **visitante/offline** continua opcional e sem login obrigatório.
2. **Cliente Flutter direto sem backend intermediário nem chaves secretas:**
   - O app utiliza apenas `supabase_flutter` no cliente com `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` (`SupabaseConfig`).
   - Nenhuma `SUPABASE_SECRET_KEY` ou *service role* entra no bundle cliente, em scripts de runtime do app ou no Git (`.env` e `.env.*` estão no `.gitignore`).
3. **Row-Level Security (RLS) estrita no Postgres:**
   - Todas as 10 tabelas de usuário (`profiles`, `user_content_packs`, `user_favorites`, `characters`, `campaigns`, `session_logs`, `campaign_notes`, `advisor_threads`, `adventures`, `memory_entries`) possuem `enable row level security`, `revoke all ... from anon`, `grant ... to authenticated` e políticas explícitas `TO authenticated` usando `(select auth.uid()) = user_id` (ou `id` em `profiles`) com `WITH CHECK` em `INSERT`/`UPDATE`.
   - Políticas e tabelas foram aplicadas via `supabase/migrations/20261207000000_init_brom_schema.sql`.
4. **Chaves BYOK de IA permanecem 100% locais:**
   - Chaves de API (Groq, Hugging Face, Anthropic) nunca são gravadas em `profiles.preferences` nem em qualquer tabela do Supabase. Elas permanecem exclusivamente em `flutter_secure_storage` (`SecureKeyStore`).

## Alternativas consideradas

- **Substituir totalmente o Drift por queries online diretas no Postgres:** descartado porque quebraria jogo offline na mesa e exigiria carregamento online para qualquer edição na ficha ou consulta do Brom.
- **Criar servidor Node.js intermediário (`@supabase/server`):** descartado no momento por introduzir infraestrutura extra desnecessária quando PostgREST + Auth + RLS estrita resolvem o isolamento de dados diretamente no cliente Flutter.

## Consequências

- **Positivas:** dados de personagens, campanhas, sessões, notas, consultas do Conselheiro, aventuras, memórias, pacotes personalizados e favoritos sobrevivem à limpeza de cache do navegador e sincronizam entre Web e Android.
- **Custos / Cuidados:** o schema do Drift (`schemaVersion: 8`) mantém a tabela `sync_tombstones`; novas entidades persistidas localmente que precisem ir para a nuvem devem ganhar espelho com RLS no Postgres e registro no `SupabaseSyncService`.
- **Segurança:** toda migration SQL nova no Postgres deve habilitar RLS, revogar `anon` e aplicar `(select auth.uid()) = user_id`.
