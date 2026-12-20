# Manual de utilização — Índice

Este é o manual do DsCode para quem usa a ferramenta no dia a dia. Ele explica
como usar a TUI e como o fluxo SDD se comporta na prática. O manual é um guia de
uso: sintaxe, argumentos, pré-condições e resultados de cada comando ficam na
referência de comandos, que aparece dentro da TUI.

**Para abrir o manual dentro do DsCode:** digite `/manual`, ou pressione `?` e
escolha **Manual**. Selecione um capítulo e pressione `Enter`. Dentro do
capítulo, `Tab` alterna entre português e inglês, `↑`/`↓` e `PgUp`/`PgDn` rolam o
texto, digitar busca no capítulo e `Esc` volta. Os caminhos exibidos são
relativos à instalação do DsCode, não ao projeto aberto.

## Capítulos

| Ordem | Capítulo | Arquivo | Responde a |
|---|---|---|---|
| 1 | Guia de uso | `docs/manual/guia.md` | Qual caminho seguir pelo seu objetivo, dicas para o dia a dia, quando seguir, estabilizar ou auditar, e perguntas frequentes. |
| 2 | Jornadas | `docs/manual/jornadas.md` | Quais são as etapas de uso, na ordem em que você as encontra, e quais categorias de comando cada uma cobre. |
| 3 | Receitas objetivas | `docs/manual/receitas.md` | Como executar um objetivo de ponta a ponta, com pré-requisitos, passos e um critério de conclusão observável. |
| 4 | Fluxo Delivery-First | `docs/manual/delivery-first.md` | O que significa "entrega primeiro", quem faz o quê, o que é impedimento e o que é pendência, e por que a certificação é separada. |
| 5 | Glossário | `docs/manual/glossario.md` | O que cada termo usado nos demais capítulos significa e onde o comportamento é definido. |

## Por onde começar

1. **Primeiro contato** — leia o [Guia de uso](guia.md) e faça a
   [Receita 1](receitas.md) (colocar o primeiro modelo em uso).
2. **Uso diário** — veja a Jornada 2 em [Jornadas](jornadas.md) e a
   [Receita 2](receitas.md) (retomar uma conversa).
3. **Trabalho com SDD** — a Jornada 3 em [Jornadas](jornadas.md) mostra o caminho
   completo; a [Receita 3](receitas.md) entrega uma spec do zero.
4. **Entender a entrega** — o [Fluxo Delivery-First](delivery-first.md) explica o
   que "entregue" garante e o que não garante.
5. **Consulta** — o [Glossário](glossario.md) é usado sob demanda.

Cada capítulo é independente e pode ser lido sozinho. A ordem acima é uma
sugestão, não uma dependência.

## Edição em inglês

Cada capítulo tem uma edição em inglês com o sufixo `_en.md`, por exemplo
`docs/manual/guia_en.md`. As duas edições têm os mesmos capítulos, na mesma
ordem, com as mesmas seções e os mesmos rótulos. Se houver divergência de
conteúdo, a edição em português é a canônica.

## O que você não encontra aqui

- **Valores de custo** — quando o valor de um custo é desconhecido, ele não é
  estimado. `/budget` mostra o custo acumulado do projeto e `/context` mostra o
  custo do contexto atual.
- **Certificação** — nenhum capítulo, receita, resultado de entrega ou veredito
  de estabilização concede `audited`. Somente um `/spec-test` explícito, com
  prova vigente, concede.

## Autoridade

- Estrutura do manual e paridade entre edições: este índice.
- Fluxo, responsabilidades e resultados dos comandos: `AGENTS.md`.
- Política de implementação, entrega e certificação: `sdd-contrato/sdd-base.txt` e `sdd-contrato/sdd-fluxo.md`.
- Sintaxe, argumentos, pré-condições e resultados: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Auditoria e certificação: `docs/spec-test.md`.
- Estabilização e ciclos: `docs/spec-stabilize.md`.
- Política de execução, custo e cache: `docs/execution-policy.md`.
