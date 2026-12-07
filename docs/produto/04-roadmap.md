# 04 · Roadmap

Marcos incrementais: cada um entrega algo **utilizável** pelo grupo. Os requisitos de cada marco estão em [02-requisitos-funcionais.md](02-requisitos-funcionais.md) (coluna *Marco*).

```mermaid
gantt
    dateFormat  YYYY-MM-DD
    axisFormat  %b
    title Roadmap Brom (estimativa, ajustável)
    section Base
    M0 Fundação                :m0, 2026-12-08, 2w
    M1 Conteúdo e Compêndio    :m1, after m0, 3w
    section Personagens
    M2 Motor de regras + Criação nível 1 :m2, after m1, 4w
    M3 Níveis, Multiclasse, Magias, Inventário :m3, after m2, 4w
    M4 Exportação e Backup     :m4, after m3, 2w
    section Mesa
    M5 Campanhas               :m5, after m4, 2w
    section Brom
    M6A Base IA e Conselheiro  :m6a, after m5, 2w
    M6B Brom One-shot          :m6b, after m6a, 4w
    M7 Brom Campanhas          :m7, after m6b, 4w
```

> As durações são estimativas para desenvolvimento em tempo parcial com apoio de agentes de IA. O que importa é a ordem.

---

## M0 · Fundação

**Objetivo:** projeto rodando em Android e Web com arquitetura, tema e navegação definidos, e riscos técnicos eliminados.

- Instalar Flutter SDK + Android SDK; criar o projeto (`flutter create`) com Android e Web.
- Estrutura de pastas e pacotes (`packages/dnd_rules`, `packages/content_model`, `packages/brom_ai`) conforme [arquitetura](../tecnico/01-arquitetura.md).
- Lints, formatação, `build_runner`, l10n (ARB pt-BR), tema claro/escuro, *shell* de navegação com as 5 abas.
- Drift funcionando em Android **e** Web (WASM).
- **Spikes de risco** (resultado registrado em ADR):
  1. Chamada com *streaming* a Groq, Hugging Face e Anthropic **a partir do navegador** (CORS) e do Android.
  2. `flutter_secure_storage` na Web.
  3. Geração de PDF com fontes embutidas em Android e Web.
- CI opcional (GitHub Actions: analyze + test + build web).

**Pronto quando:** app abre nas duas plataformas, troca de tema, navega entre abas vazias; spikes documentados.

## M1 · Conteúdo e Compêndio

**Objetivo:** SRD 5.1 em pt-BR navegável e pesquisável; conteúdo personalizado.

- Pipeline de conteúdo (`tool/content_pipeline`) gerando `assets/content/srd-5.1/` (ver [pacotes de conteúdo](../tecnico/04-pacotes-de-conteudo.md)).
- Relatório de cobertura da tradução (o que ficou sem pt-BR).
- Aba Início/Fontes: onboarding, catálogo, importação/ativação de pacotes, "Meu Conteúdo".
- Compêndio: magias e itens com busca, filtros e detalhe.
- Criação de magias e itens personalizados.
- Tela Sobre com atribuições.

**Pronto quando:** as 319 magias e todos os itens do SRD aparecem em pt-BR, buscáveis; um pacote JSON de teste importa corretamente.

## M2 · Motor de Regras + Criação de Personagem (nível 1)

- `packages/dnd_rules`: atributos, proficiência, perícias, salvaguardas, PV, CA, ataques, conjuração (ver [motor de regras](../tecnico/03-motor-de-regras-5e.md)), com testes.
- Construtor guiado completo para nível 1 (todas as raças e classes do SRD).
- Lista de personagens e ficha (somente leitura + breakdown).

**Pronto quando:** um personagem de cada classe nível 1 é criado e a ficha confere com cálculo manual pelo SRD.

## M3 · Níveis, Multiclasse, Magias e Inventário

- Subida de nível 1→20, multiclasse, XP/marco, desfazer nível.
- Vínculo de magias com validação por classe; grimório do Mago.
- Inventário: equipar, sintonizar, moedas, carga; ataques automáticos.
- Estado em jogo: PV, recursos, espaços, descansos, condições, rolador de dados.

**Pronto quando:** um Clérigo 3 / Mago 2 completo é montado com espaços, magias e CA corretos; descanso longo restaura recursos corretamente.

## M4 · Exportação e Backup

- JSON (export/import com migração), Markdown, PDF (layout próprio).
- Compartilhamento nativo/download Web.
- Backup completo e restauração; lembrete de backup.
- Exportar "Meu Conteúdo" como pacote.

**Pronto quando:** exportar → apagar → importar reproduz o personagem idêntico; o PDF é aprovado pelo mestre do grupo.

## M5 · Campanhas

- CRUD de campanhas, vínculo de personagens, personagens de referência (somente leitura).
- Diário de sessões com aplicação de XP/tesouro; PNJs, locais, missões, notas.
- Export/import de campanha.
- Aba Início vira painel.

## M6A · Base de IA + Brom Conselheiro (somente leitura)

- `packages/brom_ai`: clientes HTTPS com streaming SSE (Groq, Hugging Face, Anthropic), protocolo dual (*tool calling* nativo + fallback JSON), *backoff* 429, contador de tokens e `ContextBuilder` enxuto.
- Tela de **Chaves e Modelos de IA** em Configurações (`flutter_secure_storage`, teste de conexão, guia de chave gratuita e aviso Web).
- Ferramentas determinísticas **somente leitura** (`lookup_srd`, `inspect_character`, `inspect_campaign`, `preview_progression`) conectadas ao SRD 5.1, pacotes ativos, ficha calculada e campanhas.
- **Modo Conselheiro** na aba Brom (+ atalhos na Ficha e na Campanha) com histórico salvo por consulta.

**Pronto quando:** o jogador configura uma chave, consulta regras do SRD, recebe dicas táticas/de sinergia sobre o personagem/campanha e discute rotas de avanço sem alterar a ficha automaticamente.

## M6B · Brom One-shot

- Sessão Zero, roteiro oculto, chat narrativo com streaming, rolagens honestas, cartões de evento com Desfazer, combate simplificado, Carta X, companheiro PNJ, salvar/continuar, resumo final e exportação em Markdown.
- Persona Brom ajustada com sessões de *playtest* e bateria determinística com `FakeLlmProvider`.

**Pronto quando:** cada jogador do grupo completa uma one-shot curta sem intervenção manual na ficha.

## M7 · Brom Campanhas

- Memória de longo prazo (crônica, entidades, recuperação por palavra-chave).
- Integração com Campanhas e subida de nível entre sessões.
- Edição da memória pelo jogador.

## Futuro (backlog de ideias)

- Narração por voz (TTS) e entrada por voz.
- Ilustrações geradas de cenas/personagens.
- Bestiário para mestres humanos; gerador de encontros.
- Sincronização opcional entre dispositivos (ex.: arquivo em pasta compartilhada).
- Brom com vários jogadores locais (*hot-seat*).
- iOS e desktop.
