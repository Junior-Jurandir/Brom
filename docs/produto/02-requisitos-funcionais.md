# 02 · Requisitos Funcionais

Convenções:

- IDs: `RF-<MÓDULO>-<NNN>`. Módulos: `FON` (Fontes), `PER` (Personagens), `MAG` (Magias), `ITM` (Itens/Inventário), `CAM` (Campanhas), `EXP` (Exportação/Importação/Backup), `BRM` (Brom), `CFG` (Configurações).
- Prioridade (MoSCoW): **M** = Must, **S** = Should, **C** = Could, **W** = Won't (agora).
- Marco: ver [roadmap](04-roadmap.md).
- Critérios de aceite em formato *Dado / Quando / Então* quando útil.

---

## 1. Fontes de Conteúdo (`FON`), aba Início

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-FON-001 | No primeiro uso, exibir *onboarding* explicando o SRD 5.1 e permitindo escolher fontes ativas. | M | M1 |
| RF-FON-002 | O SRD 5.1 (pt-BR) vem embutido e não pode ser removido (pode ser o único ativo). | M | M1 |
| RF-FON-003 | Exibir uma **lista de fontes conhecidas** (catálogo) com status: *Embutida*, *Importada*, *Não disponível (importe um pacote)*. | M | M1 |
| RF-FON-004 | Importar **pacote de conteúdo** (`.brompack.json`) via seletor de arquivo; validar schema, dependências e `rulesVersion = srd-5.1`. | M | M1 |
| RF-FON-005 | Ativar/desativar cada fonte. Fontes desativadas somem do construtor, compêndio e sugestões do Brom. | M | M1 |
| RF-FON-006 | Remover pacote importado, avisando se há personagens que usam seu conteúdo. | S | M1 |
| RF-FON-007 | Conteúdo personalizado criado no app pertence à fonte especial **"Meu Conteúdo"** (sempre disponível). | M | M1 |
| RF-FON-008 | Exportar "Meu Conteúdo" como pacote para compartilhar com o grupo. | S | M4 |
| RF-FON-009 | Aba Início funciona como **painel**: fontes ativas, personagens recentes, campanha atual, botão "Continuar com Brom". | S | M5 |

**Catálogo inicial de fontes conhecidas (5e 2014):** Livro do Jogador, Guia do Mestre, Manual dos Monstros, Guia de Xanathar para Todas as Coisas, Caldeirão de Tasha de Tudo Mais, Guia do Aventureiro para a Costa da Espada, Guia de Volo para Monstros, Tomo de Inimigos de Mordenkainen, Monstros do Multiverso, Tesouro dos Dragões de Fizban. *(Somente metadados: nome, sigla e ano. Nenhum conteúdo.)*

**Aceite RF-FON-004:** *Dado* um JSON inválido, *quando* importado, *então* o app mostra os erros (campo, motivo) e nada é gravado.

---

## 2. Personagens (`PER`)

### 2.1 Lista e ficha

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-PER-001 | Listar personagens salvos (nome, raça, classes/níveis, retrato opcional), com busca. | M | M2 |
| RF-PER-002 | **Ficha** com seções: Cabeçalho, Atributos & Salvaguardas, Perícias, Combate (CA, PV, iniciativa, deslocamento, ataques), Características, Magias, Inventário, Personalidade/Notas. | M | M2 |
| RF-PER-003 | Todos os valores derivados são calculados pelo motor de regras e exibem *breakdown* ao toque (ex.: CA 16 = 10 + Armadura 4 + Escudo 2). | M | M2 |
| RF-PER-004 | Controle de estado em jogo: PV atuais/temporários, dados de vida, espaços de magia gastos, salvaguardas contra morte, condições, exaustão, inspiração, recursos de classe (ex.: Fúria). | M | M3 |
| RF-PER-005 | Descanso curto e longo aplicam recuperação conforme regras (ver motor de regras). | M | M3 |
| RF-PER-006 | Rolador de dados integrado: tocar em perícia/salvaguarda/ataque rola d20 + modificador, com vantagem/desvantagem. | S | M3 |
| RF-PER-007 | Duplicar e excluir personagem (com confirmação). | S | M2 |
| RF-PER-008 | Retrato do personagem (imagem local). | C | M3 |

### 2.2 Construtor (criação)

Fluxo guiado em etapas, com salvamento de rascunho a cada etapa:

1. **Raça** (e sub-raça) → 2. **Classe** (e subclasse, se obtida no nível 1) → 3. **Atributos** → 4. **Antecedente** → 5. **Proficiências e idiomas** (escolhas pendentes) → 6. **Equipamento inicial** → 7. **Magias** (se conjurador) → 8. **Detalhes** (nome, alinhamento, aparência, traços de personalidade, ideais, vínculos, defeitos, história) → 9. **Revisão** → Salvar.

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-PER-010 | Mostrar apenas opções das **fontes ativas**. | M | M2 |
| RF-PER-011 | Atributos por **Compra de Pontos (27)**, **Conjunto Padrão (15,14,13,12,10,8)** ou **Rolagem (4d6, descarta o menor)**, mais entrada manual (modo livre). | M | M2 |
| RF-PER-012 | Aplicar bônus raciais automaticamente, incluindo escolhas (ex.: Meio-Elfo +1 em dois atributos à escolha). | M | M2 |
| RF-PER-013 | Toda **escolha** exigida por raça/classe/antecedente (perícias, idiomas, ferramentas, estilo de luta, perícia especializada etc.) aparece como pendência até ser resolvida. | M | M2 |
| RF-PER-014 | Equipamento inicial: pacote da classe + antecedente (com escolhas "a ou b") **ou** ouro inicial por classe. | M | M2 |
| RF-PER-015 | Etapa de magias respeita truques/magias conhecidas/preparadas da classe (ver RF-MAG-020). | M | M2 |
| RF-PER-016 | A revisão destaca pendências e avisos; salvar com pendências é permitido, mas a ficha fica marcada como "incompleta". | M | M2 |
| RF-PER-017 | Explicações curtas (tooltip "?") em cada etapa para iniciantes. | S | M2 |
| RF-PER-018 | **Modo livre**: desativa validações (com selo visível "Modo livre" na ficha). | S | M3 |

### 2.3 Subida de nível e multiclasse

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-PER-020 | Subir de nível: escolher classe (atual ou nova), PV (média ou rolagem), novas características e escolhas (subclasse, Aumento de Valor de Atributo ou talento, magias etc.). | M | M3 |
| RF-PER-021 | Multiclasse valida pré-requisitos de atributo (classe atual e nova) e concede proficiências parciais conforme SRD. | M | M3 |
| RF-PER-022 | Espaços de magia de multiclasse calculados pela tabela de conjurador multiclasse; Magia de Pacto separada. | M | M3 |
| RF-PER-023 | Controle de XP com tabela de níveis **ou** progressão por marco (configurável por personagem). | S | M3 |
| RF-PER-024 | Histórico de níveis (desfazer o último nível). | S | M3 |

---

## 3. Biblioteca de Magias (`MAG`), Compêndio

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-MAG-001 | Listar todas as magias das fontes ativas com **nome e descrição em pt-BR** (SRD 5.1: 319 magias). | M | M1 |
| RF-MAG-002 | Busca por nome (pt-BR **e** inglês), sem diferenciar acentos/maiúsculas. | M | M1 |
| RF-MAG-003 | Filtros: círculo (truque a 9º), escola, classe, ritual, concentração, tempo de conjuração, componentes, fonte, personalizada. | M | M1 |
| RF-MAG-004 | Detalhe da magia: círculo, escola, tempo de conjuração, alcance, componentes (com material), duração, classes, descrição, "Em Círculos Superiores". | M | M1 |
| RF-MAG-005 | Favoritar magias. | C | M1 |
| RF-MAG-010 | **Criar magia personalizada** com todos os campos acima + listas de classe; recebe a tag visível **Personalizada**. | M | M1 |
| RF-MAG-011 | Editar/duplicar/excluir magias personalizadas; "Duplicar como personalizada" a partir de uma magia do SRD. | S | M1 |
| RF-MAG-020 | **Vincular magia ao personagem** pela biblioteca ou pela ficha. O app só permite magias da lista da(s) classe(s) conjuradora(s) do personagem, com círculo ≤ maior círculo acessível **por aquela classe**, respeitando limites de truques, magias conhecidas e preparadas. | M | M3 |
| RF-MAG-021 | Para cada magia vinculada, registrar a classe de origem (importa para atributo de conjuração em multiclasse). | M | M3 |
| RF-MAG-022 | Mago: grimório (magias copiadas) separado de magias preparadas. | M | M3 |
| RF-MAG-023 | Magias concedidas por característica (ex.: magias de domínio sempre preparadas) entram automaticamente e não contam no limite. | M | M3 |
| RF-MAG-024 | Em modo livre, permitir vincular qualquer magia (com aviso). | S | M3 |

**Aceite RF-MAG-020:** *Dado* um Clérigo 3 / Mago 2, *quando* vincular magias de Mago, *então* só aparecem magias de Mago de 1º círculo (Mago nível 2 isolado), mesmo que os espaços de multiclasse permitam 2º círculo.

---

## 4. Itens e Inventário (`ITM`)

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-ITM-001 | Catálogo de itens das fontes ativas em pt-BR: armas, armaduras, equipamento de aventura, ferramentas, montarias/veículos, bens comerciais, itens mágicos. | M | M1 |
| RF-ITM-002 | Busca e filtros: categoria, raridade, requer sintonização, custo, peso, fonte, personalizada. | M | M1 |
| RF-ITM-003 | Detalhe do item: propriedades (dano, tipo de dano, propriedades de arma, CA, requisito de Força, desvantagem em Furtividade), custo, peso, descrição. | M | M1 |
| RF-ITM-010 | Criar item personalizado (inclusive arma, armadura e item mágico com bônus), com tag **Personalizado**. | M | M1 |
| RF-ITM-020 | Adicionar item ao inventário de um personagem salvo (pela biblioteca ou pela ficha), com quantidade. | M | M3 |
| RF-ITM-021 | Equipar/desequipar; armaduras e escudos equipados alteram a CA, armas geram linhas de ataque automaticamente. | M | M3 |
| RF-ITM-022 | Sintonização com limite de 3 itens. | M | M3 |
| RF-ITM-023 | Moedas (PC, PP, PE, PO, PL) com conversão opcional. | M | M3 |
| RF-ITM-024 | Peso total vs. capacidade de carga; aviso quando exceder. | S | M3 |
| RF-ITM-025 | Notas por item (ex.: "presente do ferreiro"). | C | M3 |
| RF-ITM-026 | Containers (mochila, bolsa). | W | — |

---

## 5. Campanhas (`CAM`)

Como não há servidor, cada jogador mantém **sua cópia local** da campanha; o compartilhamento é por arquivo.

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-CAM-001 | CRUD de campanhas: nome, descrição/sinopse, mestre (nome livre ou "Brom"), fontes usadas, status (ativa, pausada, concluída), imagem de capa opcional. | M | M5 |
| RF-CAM-002 | Vincular um ou mais personagens locais à campanha (um personagem pode estar em várias). | M | M5 |
| RF-CAM-003 | Personagens de outros jogadores: importar JSON como **somente leitura** ("cópia de referência") para ver o grupo. | S | M5 |
| RF-CAM-004 | Diário de sessões: data, título, resumo, XP e tesouro recebidos (opção de aplicar aos personagens vinculados). | M | M5 |
| RF-CAM-005 | Registros: PNJs, locais, missões (abertas/concluídas), notas livres. | S | M5 |
| RF-CAM-006 | Exportar/importar campanha (`.bromcampaign.json`) para compartilhar com o grupo. | S | M5 |
| RF-CAM-007 | Campanhas jogadas com o Brom aparecem aqui automaticamente, com o diário gerado pelo Brom. | M | M7 |

---

## 6. Exportação, Importação e Backup (`EXP`)

Detalhes técnicos: [05-exportacao-importacao.md](../tecnico/05-exportacao-importacao.md).

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-EXP-001 | Exportar personagem em **JSON** (schema versionado), incluindo conteúdo personalizado usado. | M | M4 |
| RF-EXP-002 | Importar personagem JSON; se faltar conteúdo de alguma fonte, avisar e manter as referências (exibidas como "conteúdo ausente"). | M | M4 |
| RF-EXP-003 | Exportar personagem em **Markdown** legível (para colar no Discord/Obsidian). | M | M4 |
| RF-EXP-004 | Exportar personagem em **PDF** com layout próprio inspirado na ficha clássica (3 páginas: principal, detalhes, magias). | M | M4 |
| RF-EXP-005 | Compartilhar arquivos exportados pelo menu de compartilhamento nativo (Android) ou download (Web). | M | M4 |
| RF-EXP-006 | **Backup completo** (todos os personagens, campanhas, conteúdo personalizado, aventuras do Brom, configurações *exceto* chaves de API) em um arquivo; e restauração. | M | M4 |
| RF-EXP-007 | Lembrete periódico de backup (especialmente na Web, onde limpar dados do navegador apaga tudo). | S | M4 |
| RF-EXP-008 | Exportar log de aventura do Brom em Markdown. | S | M6B |

---

## 7. Brom, Mestre de RPG com IA (`BRM`)

Detalhes: [06-brom-mestre-ia.md](../tecnico/06-brom-mestre-ia.md) · [ADR 0008](../adr/0008-brom-conselheiro-e-contexto-srd-campanha.md).

### 7.1 Conselheiro da Mesa (somente leitura)

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-BRM-015 | Modo **Conselheiro** somente leitura com consulta ao **SRD 5.1** (e pacotes ativos), à ficha do personagem e aos dados da campanha. | M | M6A |
| RF-BRM-016 | Dar dicas táticas de uso da ficha (recursos, magias, ataques) e sinergia com o grupo (incluindo fichas de referência) quando solicitado, sem alterar dados automaticamente. | M | M6A |
| RF-BRM-017 | Simular e discutir rotas de avanço de nível, pré-requisitos de multiclasse e magias elegíveis usando o motor determinístico (`dnd_rules`). | M | M6A |
| RF-BRM-018 | Atalhos *"Pedir dica ao Brom"* na Ficha do Personagem e na tela de Campanha, com histórico persistido das consultas. | S | M6A |

### 7.2 One-shot (MVP)

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-BRM-001 | Iniciar one-shot escolhendo um personagem salvo (1 jogador, 1 personagem). | M | M6B |
| RF-BRM-002 | **Sessão Zero** rápida: tom (heroico, sombrio, cômico, investigativo), duração estimada (curta ~30 min / média ~1 h / longa ~2 h), temas a evitar (*linhas*) e temas a tratar com cuidado (*véus*). | M | M6B |
| RF-BRM-003 | Brom gera um **roteiro oculto** da aventura (gancho, cenas, PNJs, encontros com monstros do SRD, segredos, recompensas) adequado ao nível do personagem. | M | M6B |
| RF-BRM-004 | Interface de chat narrativo com *streaming* do texto, ações rápidas sugeridas e campo livre. | M | M6B |
| RF-BRM-005 | **Rolagens honestas:** quando um teste é necessário, o app pede a rolagem ao jogador, que escolhe *rolar no app* ou *informar resultado de dado físico*. Rolagens de PNJs/monstros são feitas pelo app e exibidas. | M | M6B |
| RF-BRM-006 | Ficha integrada: dano, cura, espaços de magia, itens ganhos/perdidos, condições e XP são aplicados na ficha **real** via ferramentas do app e exibidos como "cartões de evento". | M | M6B |
| RF-BRM-007 | Combate simplificado (teatro da mente): iniciativa, turnos, PV de monstros, condições, controlados pelo app. | M | M6B |
| RF-BRM-008 | Desfazer o último evento de estado (ex.: dano aplicado errado). | S | M6B |
| RF-BRM-009 | Botão **Carta X**: Brom interrompe, ajusta a cena e evita o tema. | M | M6B |
| RF-BRM-010 | Salvar e continuar a aventura depois (estado persistido localmente). | M | M6B |
| RF-BRM-011 | Ao final: resumo da aventura, recompensas aplicadas e opção de exportar o log. | M | M6B |
| RF-BRM-012 | Opção de companheiro PNJ controlado pelo Brom para jogos solo em níveis baixos. | S | M6B |
| RF-BRM-013 | Mostrar consumo estimado de tokens da sessão e alertar sobre limites do plano gratuito. | S | M6A |
| RF-BRM-014 | Modo "dados visíveis/ocultos": mostrar ou não a CD dos testes ao jogador. | C | M6B |

### 7.3 Campanhas com o Brom

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-BRM-020 | Iniciar campanha solo com o Brom; criada também como Campanha (RF-CAM-007). | M | M7 |
| RF-BRM-021 | **Memória de longo prazo:** crônica por sessão, registro de PNJs, locais, facções e missões, consultados pelo Brom. | M | M7 |
| RF-BRM-022 | Jogador pode ver e editar a memória (corrigir fatos). | S | M7 |
| RF-BRM-023 | Subida de nível entre sessões usando o fluxo do construtor. | M | M7 |
| RF-BRM-024 | Vários jogadores na mesma sessão. | W | — |

---

## 8. Configurações (`CFG`)

| ID | Requisito | Prior. | Marco |
|---|---|---|---|
| RF-CFG-001 | Cadastrar chave de API por provedor (**Groq**, **Hugging Face**, **Anthropic**), testar conexão e escolher provedor/modelo padrão do Brom. | M | M6A |
| RF-CFG-002 | Chaves guardadas em armazenamento seguro; exibidas mascaradas; botão para apagar. | M | M6A |
| RF-CFG-003 | Guia passo a passo (com links) de como gerar chave gratuita em cada provedor. | S | M6A |
| RF-CFG-004 | Tema claro/escuro/sistema; tamanho de fonte da narrativa. | S | M0 |
| RF-CFG-005 | Unidades: métrico (padrão, 1,5 m por quadrado) ou imperial. | S | M1 |
| RF-CFG-006 | Tela "Sobre": versão, licença CC-BY do SRD e créditos da tradução. | M | M1 |
