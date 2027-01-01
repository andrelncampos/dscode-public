# Manual de utilização — Guia de uso

Este guia responde à pergunta "o que eu faço agora?". Ele mostra o caminho mais
curto para cada objetivo, dicas para o dia a dia e a decisão entre seguir,
estabilizar ou auditar. Não substitui a referência de comandos nem os demais
capítulos do manual.

## Escolha seu caminho

| Se você quer... | Comece por... |
| --- | --- |
| Conhecer o DsCode em poucos minutos | `/quickstart` — tour guiado pelo pipeline SDD |
| Configurar o primeiro modelo e conversar | [Jornadas](jornadas.md) (Jornada 1) e [Receitas](receitas.md) (Receita 1) |
| Usar o DsCode como assistente no dia a dia | [Jornadas](jornadas.md) (Jornada 2) e as dicas abaixo |
| Entregar uma funcionalidade com SDD | [Receitas](receitas.md) (Receita 3) e [Fluxo Delivery-First](delivery-first.md) |
| Revisar e corrigir código já entregue | `/spec-stabilize <spec-number>` — opcional, nunca certifica |
| Certificar formalmente uma spec | `/spec-test <spec-number>` — somente sob solicitação explícita |
| Investigar um erro ou entender o estado atual | [Receitas](receitas.md) (Receita 8) e `/spec-debug <spec-number>` |
| Entender o significado de um termo | [Glossário](glossario.md) |
| Ler o manual dentro da TUI | `/manual` ou `?` → **Manual**; `Enter` abre o capítulo e `Tab` alterna PT/EN |

## Primeiro contato

1. **Cadastre um modelo** — digite `/model`. Na aba **Modelos**, escolha
   **Adicionar modelo** e siga as opções numeradas (nuvem, OpenRouter ou endpoint
   local). O cadastro testa a conexão e grava a credencial cifrada em
   `.dscode/settings.json`. Para gerenciar esquemas e associações depois, use
   `/scheme`; `/settings` abre a central de configurações.
   Na revisão, **Tool calls** e **Multimodal** já vêm ligados quando o modelo é
   conhecido por suportá-los. `T` e `M` alteram; para mudar depois, use `E`
   (editar) no cadastro. Em um modelo que o DsCode não conhece, confira o
   **Multimodal**: ele começa desligado.
2. **Abra uma conversa focada** — `/new`. Diga o objetivo, o que já tentou e como
   você vai reconhecer o sucesso.
3. **Oriente-se pelo manual e pelo tour** — `/quickstart` mostra o pipeline SDD em
   ação; `/manual` (ou `?` → **Manual**) lista os capítulos; `/context` e `/budget`
   mostram contexto e custo acumulado.

## No dia a dia

- **Uma conversa por assunto.** Use `/new` para começar limpo, `/resume` para
  retomar uma conversa anterior e `/continue` para voltar à conversa ativa.
- **Não perca trabalho em andamento.** `/stash-save` guarda o rascunho do prompt;
  `/stash-list` mostra os rascunhos guardados; `/undo` restaura um ponto anterior
  elegível.
- **Dê contexto verificável.** Cite arquivos e o comportamento esperado; peça ao
  agente para ler o código relevante antes de alterar e verificar depois.
- **Regras persistentes.** `/steering-add` grava uma regra que vale em todas as
  sessões; `/steering-list`, `/steering-alter` e `/steering-remove` administram
  essas regras. `/skills` e `/skill` sem argumentos abrem a Central de Skills
  (listar, buscar, criar, editar, importar, duplicar, ativar/desativar,
  selecionar, excluir e recarregar sem escrever YAML); os subcomandos textuais
  de `/skill` continuam disponíveis para automação. `/mcp` mostra os servidores
  e ferramentas externas conectados.
- **Acompanhe o consumo.** `/context` mostra tokens, janela, cache, mensagens e
  custo do contexto atual; `/budget` mostra o custo acumulado do projeto.
- **Registre o que não pode desaparecer.** `/notes-add <text> --deadline` cria uma
  nota; `/notes` lista e `/notes-status <id> <status>` atualiza o status.
- **Documentação externa.** `/docs-status` mostra o estado do DocsSearch e
  `/docs-search <query>` consulta a documentação técnica.
- **Quando algo sai dos trilhos.** `/status` mostra o estado compacto do ambiente,
  `/turns` os últimos turnos e `/report` gera um relatório sem dados sensíveis.

## Fluxo SDD sem mistério

```text
/spec-plan  →  /spec-pipe  →  implemented
                                   ├─ /spec-stabilize (opcional, seletivo)
                                   └─ /spec-test (explícito) → audited
```

- **Planejar e especificar:** `/spec-init` prepara a estrutura SDD na primeira
  vez; `/spec-plan` registra o trabalho no roadmap; `/spec-new <spec-number>`
  escreve requisitos, design e tarefas.
- **Entregar:** `/spec-pipe <spec-number>` executa `spec-new → spec-implement` e
  entrega a implementação. O comando termina com `COMPLETED`,
  `COMPLETED_WITH_WARNINGS` ou `BLOCKED`, e nenhum deles concede `audited`.
  `/spec-implement <spec-number>` executa a implementação diretamente, sob a
  mesma política.
- **Validar:** durante a implementação o agente faz checagens proporcionais e os
  testes ligados à mudança. O bundle de qualidade do projeto, a suíte direcionada
  e os comandos declarados por tarefa **não** são executados como condição de
  entrega; eles continuam disponíveis como ação explícita sua (CI, hook de push) e
  dentro do `/spec-test`.
- **Acompanhar:** `/spec-status [spec-number]` e `/spec-list` mostram o estado;
  `/spec-debug <spec-number>` mostra evidências e o próximo passo sem alterar
  estado.

### Seguir, estabilizar ou auditar?

| Pergunta | Resposta prática |
| --- | --- |
| Terminei `/spec-pipe` em `implemented`. Preciso fazer mais? | Não. `implemented` já é a entrega. Você pode seguir para a próxima spec. |
| Preciso rodar `/spec-stabilize` em toda spec entregue? | Não. É opcional e seletivo: use quando a spec for crítica ou complexa, houver suspeita de defeito, ou antes de uma auditoria ou release importante. |
| Quando rodar `/spec-test`? | Quando precisar de certificação formal (`audited`) ou de um relatório de auditoria estruturado. É a única autoridade que concede `audited` e roda somente sob solicitação explícita. |
| Vou usar os dois. Em que ordem? | Primeiro `/spec-stabilize`, depois `/spec-test`. A estabilização pode alterar código; a auditoria deve avaliar a versão final. |
| O que acontece se `/spec-test` encontrar problemas? | A spec continua `implemented`, nenhuma tarefa é reaberta e o relatório fica em `.dscode/reports/`. O próximo passo é `/spec-stabilize` ou um novo `/spec-plan` em outra sessão. |
| `/spec-stabilize` certifica? | Nunca. Ele pode corrigir código, mas não concede `audited`, não executa `/spec-test` e não altera o roadmap. `CONVERGED` não é `audited`. |
| Toda melhoria sugerida por uma auditoria precisa ser feita? | Não. Defeitos críticos ou graves devem ser corrigidos; moderados podem ficar registrados como pendência; melhorias opcionais não são defeitos e não obrigam nova rodada. |
| Quando posso encerrar a estabilização? | Quando não resta defeito crítico ou grave aberto no escopo e as verificações proporcionais foram registradas. Pendências moderadas continuam visíveis e não impedem o encerramento; sucesso operacional não é certificação — `/spec-test` decide `audited`. |
| Quando é recomendável iniciar a homologação real? | Depois da entrega e, quando a spec for crítica ou complexa, de uma estabilização sem achado crítico ou grave aberto. A homologação real usa o ambiente e as integrações reais; ela não substitui o `/spec-test` nem é concedida por ele. |

## Perguntas frequentes

- **Onde encontro o manual dentro do DsCode?** Digite `/manual` ou pressione `?`
  e escolha **Manual**. Selecione um capítulo e pressione `Enter` para ler dentro
  da TUI. Dentro do capítulo, digite para buscar, use `↑`/`↓` ou `PgUp`/`PgDn`
  para rolar, `Tab` para alternar português e inglês e `Esc` para voltar à lista.
  Os caminhos exibidos são relativos à instalação do DsCode, não ao projeto
  aberto.
- **Retomei a sessão e perdi o que estava digitando.** Use `/stash-save` antes de
  sair do prompt; o rascunho fica disponível em `/stash-list`.
- **O contexto cresceu e as respostas pioraram.** Veja `/context` e `/turns`;
  comece um assunto novo com `/new` e retome o antigo com `/resume` quando
  precisar.
- **Como vejo quanto já gastei?** `/budget` mostra o acumulado do projeto e
  `/context` mostra o custo do contexto atual.
- **Uma execução falhou ou uma spec parou no meio.** Use `/spec-debug
  <spec-number>` para ver roadmap, lock, execução, assurance e proof, e `/report`
  para gerar um relatório sem dados sensíveis.
- **Um erro apareceu no chat — o que faço?** O DsCode mostra o que aconteceu, o
  que foi preservado e a ação recomendada; quando existe um comando aplicável,
  ele aparece na própria mensagem (por exemplo, `/openrouter-adjust` para
  incompatibilidade de endpoint no OpenRouter). O diagnóstico técnico completo
  continua nos logs (`.dscode/logs/`) e em `/report session active`; a
  apresentação amigável não altera o estado da execução.
- **Como interpreto avisos e impedimentos?** `✓` concluído, `!` aviso com
  pendências e `✗` falha; uma operação interrompida a seu pedido não é tratada
  como falha, e uma entrega concluída não significa certificação — `/spec-test`
  é uma ação separada.
- **Onde ficam os relatórios e ledgers?** Relatórios de auditoria em
  `.dscode/reports/`; ledger de estabilização em `.dscode/stabilize/`.
- **Posso alternar com o Claude Code?** Sim. Com o Claude Code no computador, o
  DsCode cria em `.claude/` as skills `/spec-plan`, `/spec-new`,
  `/spec-implement`, `/spec-pipe` e `/spec-list` para ele. Para continuar aqui,
  abra o DsCode no projeto e peça para continuar, ou rode
  `/spec-implement <spec-number>`: as tarefas já concluídas não são refeitas.
- **Os testes do projeto rodam durante o `/spec-pipe`?** Não como condição de
  entrega. Rode-os explicitamente pela CI, pelo hook de push ou dentro do
  `/spec-test`.

## Autoridade

- Estrutura do manual e paridade entre edições: `docs/manual/README.md`.
- Fluxo, responsabilidades e resultados dos comandos: `AGENTS.md`.
- Sintaxe, argumentos, pré-condições e resultados de cada comando: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Vocabulário de categorias: `TUI_COMMAND_CATEGORIES`, em `src/ui/core/tui-command-catalog.ts`.
- Política de implementação, entrega e certificação: `sdd-contrato/sdd-base.txt` e `sdd-contrato/sdd-fluxo.md`.
- Auditoria e certificação: `docs/spec-test.md`.
- Estabilização e ciclos: `docs/spec-stabilize.md`.
- Política de execução, custo e cache: `docs/execution-policy.md`.
- Relatórios de auditoria: `.dscode/reports/`.
- Ledger de estabilização: `.dscode/stabilize/`.
