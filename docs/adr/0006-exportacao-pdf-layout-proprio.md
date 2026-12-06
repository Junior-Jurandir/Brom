# 0006 · Exportação de ficha em PDF com layout próprio de 3 páginas

- **Status:** Aceita
- **Data:** 2026-12-05

## Contexto

O usuário deseja exportar personagens em PDF com visual inspirado na ficha clássica oficial de D&D 5e (`RF-EXP-004`), além de Markdown e JSON. Redistribuir o arquivo PDF oficial da Wizards of the Coast dentro do pacote do aplicativo envolve restrições de redistribuição e limita o suporte dinâmico a páginas extras de magias e inventário em Android e Web.

## Decisão

Gerar um **PDF com layout próprio de até 3 páginas A4** inspirado na organização clássica da ficha 5e, construído inteiramente em código Dart com `pdf` + `printing` e fontes empacotadas (`Cinzel`, `Inter`, `Alegreya`), sem redistribuir o PDF oficial.

## Alternativas consideradas

- **Preencher campos AcroForm do PDF oficial embutido:** risco de licenciamento na redistribuição do template e quebra de layout com listas longas de magias/itens.

## Consequências

- Funciona offline e de forma idêntica em **Android** (via `Isolate.run` + `share_plus`) e **Web** (download direto).
- O PDF inclui rodapé com atribuição CC-BY-4.0 do SRD 5.1 e omite automaticamente a 3ª página (Magias) para personagens não-conjuradores.
- No futuro, caso desejado, pode-se adicionar como recurso opcional o preenchimento de um PDF oficial fornecido pelo próprio usuário.
