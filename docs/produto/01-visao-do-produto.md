# 01 · Visão do Produto

## 1. Visão

> Ser o **companheiro de mesa** de um grupo de amigos que joga D&D 5e: montar personagens sem erro de regra, consultar magias e itens em português e, quando não houver mestre disponível, **sentar à lareira com Brom** e viver uma aventura.

## 2. Problema

| Dor | Hoje | Com o Brom |
|---|---|---|
| Montar personagem exige consultar várias tabelas e é fácil errar (proficiência, espaços de magia, multiclasse). | Planilhas, fichas de papel, apps em inglês. | Construtor guiado que valida as regras do SRD 5.1. |
| Magias e itens em pt-BR espalhados em PDFs. | Busca manual. | Compêndio offline com busca e filtros. |
| Compartilhar ficha com o mestre/grupo. | Fotos, PDFs editados à mão. | Exportação em PDF, Markdown e JSON reimportável. |
| Vontade de jogar sem o grupo reunido. | Não joga. | One-shots solo com o Brom (Mestre IA). |

## 3. Público e personas

Uso **pessoal**, entre o autor e seus jogadores (grupo pequeno, ~3–8 pessoas). Não haverá publicação em lojas.

| Persona | Perfil | O que mais valoriza |
|---|---|---|
| **Iniciante (Lia)** | Primeira campanha, não domina as regras. | Construtor guiado, explicações, nada de erro de cálculo. |
| **Veterano (Caio)** | Joga há anos, usa homebrew. | Pacotes de conteúdo, itens/magias personalizadas, multiclasse, ficha rápida. |
| **Mestre do grupo (Jurandir)** | Organiza campanhas. | Receber fichas em JSON/PDF, registrar campanhas e sessões. |
| **Jogador solo (Rafa)** | Quer jogar entre as sessões. | Brom: narrativa envolvente, regras justas, salvar e continuar depois. |

## 4. Proposta de valor

1. **Regras corretas por padrão.** O motor de regras calcula tudo a partir das escolhas.
2. **Tudo em português**, com terminologia consistente (ver [glossário](../glossario.md)).
3. **Funciona sem internet** (exceto o Brom) e sem criar conta.
4. **Seu conteúdo, suas regras:** pacotes JSON importáveis e conteúdo personalizado.
5. **Um mestre sempre disponível:** Brom, com dados honestos e ficha integrada.

## 5. Escopo

### Dentro do escopo (v1)

- Regras **D&D 5e SRD 5.1** (2014).
- Plataformas **Android** e **Web** (PWA).
- Fontes de conteúdo: SRD 5.1 embutido + pacotes JSON importados.
- Construtor de personagem níveis 1–20, multiclasse, subida de nível.
- Compêndio de magias e itens com conteúdo personalizado.
- Inventário, moedas, sintonização, carga.
- Campanhas locais com diário de sessões.
- Exportação PDF (layout próprio), Markdown, JSON e backup completo.
- Brom: one-shots solo (1 jogador, 1 personagem), depois campanhas solo.
- IA via chave própria (BYOK): Groq, Hugging Face ou Anthropic.

### Fora do escopo (por enquanto)

- Regras 2024 (SRD 5.2) e conteúdo de livros protegidos embutido.
- Servidor, contas, sincronização na nuvem, multiplayer online.
- Brom com vários jogadores simultâneos.
- iOS e desktop (o Flutter permite, mas não são prioridade).
- Mapas táticos/grid, tokens, VTT.
- Ferramentas de mestre humano (bestiário completo, gerador de encontros). Talvez no futuro.

## 6. Métricas de sucesso (uso pessoal)

| Métrica | Meta |
|---|---|
| Personagem nível 1 criado do zero | ≤ 10 minutos para iniciante |
| Erros de regra encontrados na ficha gerada | 0 em revisão do mestre |
| Grupo usando o app para fichas | 100% dos jogadores da mesa |
| One-shot com Brom concluída do início ao fim | ≥ 1 por jogador nos primeiros meses |
| Ficha exportada e reimportada sem perda | 100% dos campos |

## 7. Princípios de produto

- **Ficha é a fonte da verdade.** Tudo (inclusive o Brom) lê e escreve na mesma ficha.
- **Transparência:** toda rolagem e mudança de estado é visível ao jogador.
- **Liberdade com aviso:** o app valida regras, mas permite *modo livre* (homebrew/acordo com o mestre) com sinalização clara.
- **Mobile primeiro, Web confortável.**
