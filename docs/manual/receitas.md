# Manual de utilização — Receitas objetivas

Este capítulo reúne receitas de ponta a ponta. Cada receita parte de um objetivo,
executa comandos publicados na referência e termina em um resultado observável.
Para decidir qual receita seguir antes de começar, consulte o
[Guia de uso](guia.md).

## Como ler uma receita

- **Objetivo** — o resultado que a receita produz.
- **Pré-requisitos** — o que precisa estar verdadeiro antes do primeiro passo.
- **Passos** — comandos na ordem, cada um com o resultado que deve aparecer.
- **Critério de conclusão** — a evidência objetiva de que a receita terminou.
- **Se não funcionar** — o que consultar antes de repetir.

Toda receita segue três regras:

1. Nenhum passo usa um comando que a referência não publique.
2. Nenhum passo depende de uma conversa anterior; a pré-condição é sempre
   declarada.
3. Nenhuma receita concede `audited`. Certificação é um ato separado, pedido com
   `/spec-test`.

## Receita 1 — Colocar o primeiro modelo em uso

**Objetivo:** sair de nenhum modelo cadastrado para uma conversa usando o modelo
padrão escolhido, com o custo acumulado visível.

**Pré-requisitos:** DsCode instalado e terminal aberto na raiz do projeto.

**Comandos usados:** `/model`, `/settings`, `/new`, `/budget`.

**Passos:**

1. `/model` — **resultado:** o painel "Modelos do projeto" abre na aba **Modelos**.
2. Escolha **Adicionar modelo** e siga as opções numeradas (nuvem, OpenRouter ou endpoint local) — **resultado:** a conexão é testada e a credencial fica gravada cifrada em `.dscode/settings.json`.
3. Ainda no painel, escolha **Trocar modelo padrão** — **resultado:** o modelo escolhido passa a ser o padrão.
4. `/settings` (opcional) — **resultado:** a central de configurações abre e a alteração escolhida é aplicada.
5. `/new` — **resultado:** uma conversa nova é iniciada.
6. Envie uma mensagem curta — **resultado:** a resposta chega usando o modelo padrão.
7. `/budget` — **resultado:** o custo acumulado do projeto é exibido a partir de `.dscode/budget.md`.

**Resultado esperado:** o modelo padrão está em uso, uma resposta foi recebida e o
custo acumulado está visível.

**Critério de conclusão:** uma resposta foi recebida na conversa nova e `/model`
mostra o modelo escolhido como padrão; `/budget` abre o resumo acumulado.

**Se não funcionar:** confirme que há um modelo cadastrado na aba **Modelos** de
`/model`. Se a resposta não chegar, `/status` mostra o estado do LLM e `/context`
mostra tokens, janela e cache do contexto atual. O custo por chamada não é
estimado por esta receita.

## Receita 2 — Retomar uma conversa interrompida sem perder o rascunho

**Objetivo:** guardar o texto do prompt, voltar para uma conversa anterior e
revisar o contexto antes de continuar.

**Pré-requisitos:** janela do DsCode aberta e ao menos uma conversa salva na
memória do projeto.

**Comandos usados:** `/status`, `/stash-save`, `/resume`, `/continue`, `/context`,
`/turns`.

**Passos:**

1. `/status` — **resultado:** o status compacto de sessões, snapshots, índice, LLM, MCP e configurações é exibido.
2. Termine o texto que está no campo com `/stash-save` — **resultado:** o rascunho atual do prompt é guardado e o campo é liberado. Pule este passo se o campo estiver vazio.
3. `/resume` — **resultado:** o seletor de conversas anteriores é exibido e a conversa escolhida passa a ser a ativa.
4. `/continue` — **resultado:** a conversa ativa é retomada; quando não há uma, o seletor de conversas anteriores é exibido.
5. `/context` — **resultado:** tokens, janela, cache, mensagens e custo do contexto atual são exibidos.
6. `/turns` — **resultado:** a tabela dos últimos turnos e um resumo gerado por modelo auxiliar são exibidos.

**Resultado esperado:** a conversa anterior está ativa, o rascunho foi guardado e
os números do contexto atual estão visíveis.

**Critério de conclusão:** a conversa escolhida está ativa, o rascunho foi guardado
e `/context` mostra o estado do contexto atual.

**Se não funcionar:** `/resume` exige ao menos uma conversa salva e `/turns` exige
ao menos um turno registrado. `/turns` usa um modelo auxiliar; quando o custo não
é informado, ele permanece desconhecido.

## Receita 3 — Entregar uma spec do zero

**Objetivo:** planejar, escrever e implementar uma spec até o resultado terminal
da entrega.

**Pré-requisitos:** terminal na raiz do projeto. A estrutura SDD pode ainda não
existir; o passo 1 a cria.

**Comandos usados:** `/spec-init`, `/spec-plan`, `/spec-new <spec-number>`,
`/spec-pipe <spec-number>`, `/spec-status <spec-number>`, `/spec-list`.

**Passos:**

1. `/spec-init` (somente se `management/` ainda não existir) — **resultado:** a estrutura SDD é criada com vision, arch, roadmap, ADR e lessons, e o `AGENTS.md` é preparado.
2. `/spec-plan` — **resultado:** o roadmap é atualizado com as specs planejadas e a visão é alinhada ao resultado.
3. `/spec-new <spec-number>` — **resultado:** requisitos, design e tarefas da spec são criados e validados. O passo é opcional quando o `/spec-pipe` já vai revalidar os documentos.
4. `/spec-pipe <spec-number>` — **resultado:** a spec percorre `spec-new` e `spec-implement` e o resultado terminal descreve a entrega: `COMPLETED`, `COMPLETED_WITH_WARNINGS` ou `BLOCKED`.
5. `/spec-status <spec-number>` — **resultado:** o status detalhado da spec é exibido.
6. `/spec-list` — **resultado:** todas as specs são listadas com o status do roadmap.

**Resultado esperado:** a spec foi entregue com um resultado terminal observado e
seu estado está registrado.

**Critério de conclusão:** um resultado terminal foi observado e
`/spec-status <spec-number>` mostra o estado registrado da spec. Nenhum dos três
resultados terminais concede `audited`; a certificação é a Receita 6.

**Se não funcionar:** `/spec-debug <spec-number>` mostra roadmap, lock, execução,
assurance, contrato e proof sem alterar estado. Para selecionar várias specs, use
`/spec-pipe <primeira>,<segunda>` ou `/spec-pipe <primeira>..<última>`, sempre na
ordem canônica do roadmap; o resultado é único para a seleção.

## Receita 4 — Escrever uma spec para revisão antes de implementar

**Objetivo:** produzir os documentos da spec e conferir o painel de assurance sem
executar implementação.

**Pré-requisitos:** estrutura SDD inicializada e spec registrada no roadmap.

**Comandos usados:** `/spec-new <spec-number>`, `/assurance <specId>`,
`/spec-status <spec-number>`.

**Passos:**

1. `/spec-new <spec-number>` — **resultado:** requisitos, design e tarefas são criados e validados, e o estado verificado é registrado.
2. `/assurance <specId>` — **resultado:** o painel de assurance é exibido com o estado de completion e as evidências.
3. `/spec-status <spec-number>` — **resultado:** o status detalhado da spec é exibido.

**Resultado esperado:** os documentos da spec estão validados e o painel de
assurance está disponível, sem implementação executada.

**Critério de conclusão:** os documentos existem em `management/specs/`, o painel
de assurance abre e a spec não avançou para implementação.

**Se não funcionar:** `/assurance` exige assurance gerado por `/spec-new`.
Confirme que a spec está no roadmap e use `/spec-debug <spec-number>` para ver
contrato e proof.

## Receita 5 — Implementar uma spec já escrita

**Objetivo:** executar as tarefas de uma spec verificada sem passar pelo
`/spec-pipe`.

**Pré-requisitos:** documentos verificados e tarefas pendentes.

**Comandos usados:** `/spec-status <spec-number>`, `/spec-implement <spec-number>`.

**Passos:**

1. `/spec-status <spec-number>` — **resultado:** o status detalhado confirma o estado da spec e as tarefas pendentes.
2. `/spec-implement <spec-number>` — **resultado:** as tarefas são implementadas e o estado de cada uma é registrado.
3. `/spec-status <spec-number>` — **resultado:** o estado registrado da spec é exibido.

**Resultado esperado:** as tarefas da spec foram implementadas e o estado de cada
uma está registrado, sem certificação.

**Critério de conclusão:** a execução terminou e o estado das tarefas foi
registrado. A receita entrega implementação; ela não certifica a spec.

**Se não funcionar:** se os documentos estiverem ausentes ou precisarem ser
revalidados, use a Receita 3 — o `/spec-pipe` executa `spec-new` antes de
implementar. `/spec-implement` exige documentos verificados.

## Receita 6 — Auditar e certificar uma spec entregue

**Objetivo:** executar a auditoria de uma spec implementada e ler o relatório
gravado.

**Pré-requisitos:** spec implementada e elegível para auditoria.

**Comandos usados:** `/spec-status <spec-number>`, `/spec-test <spec-number>`.

**Passos:**

1. `/spec-status <spec-number>` — **resultado:** o status detalhado confirma que a spec está implementada.
2. `/spec-test <spec-number>` — **resultado:** o relatório de auditoria é exibido com o veredito e o caminho do relatório gravado.
3. Leia o relatório em `.dscode/reports/spec-test-<spec>-<timestamp>.json` e a edição `.md` correspondente — **resultado:** cada achado traz identificação, requisito afetado, evidência e recomendação.
4. `/spec-status <spec-number>` — **resultado:** o status do roadmap após a auditoria é exibido.

**Resultado esperado:** o relatório de auditoria está gravado e o veredito foi
exibido; `audited` só aparece com conformidade integral.

**Critério de conclusão:** o relatório existe no caminho exibido. A spec passa a
`audited` somente quando a conformidade é comprovada integralmente. Uma auditoria
com achados é uma execução bem-sucedida da ferramenta: a spec permanece
`implemented`.

**Se não funcionar:** a auditoria não corrige código, specs ou contratos, não
reabre tarefas e não executa reparos automáticos. Com achados, a próxima ação é a
Receita 7 (`/spec-stabilize`) ou um novo planejamento com `/spec-plan` em outra
sessão, revalidando cada achado contra o código atual. Uma spec já `audited`
reutiliza a certificação anterior, sem rodar gates nem gravar um novo relatório.

## Receita 7 — Estabilizar uma entrega

**Objetivo:** investigar e resolver problemas da implementação entregue até
convergir ou esgotar o orçamento de ciclos.

**Pré-requisitos:** spec com implementação entregue.

**Comandos usados:** `/spec-stabilize <spec-number>`,
`/spec-stabilize --cycles N <spec-number>`, `/spec-status <spec-number>`.

**Passos:**

1. `/spec-stabilize <spec-number>` — **resultado:** os achados são investigados e o veredito do ciclo é exibido. O comando aceita várias specs separadas por vírgula e o intervalo `<primeira>..<última>`.
2. Opcional: `/spec-stabilize --cycles N <spec-number>` — **resultado:** o orçamento de ciclos da invocação é aplicado. O padrão é 3 e o máximo é 6.
3. `/spec-status <spec-number>` — **resultado:** o status do roadmap é exibido; a estabilização não altera o roadmap.

**Resultado esperado:** a revisão produziu um veredito de estabilização sem
alterar o roadmap e sem certificar a spec.

**Critério de conclusão:** um veredito terminal foi observado: `CONVERGED`,
`PARTIAL`, `STALLED`, `INTERRUPTED` ou `BLOCKED`. Nenhum deles é `audited`, e
`CONVERGED` não certifica a spec.

**Se não funcionar:** a invocação roda em sessão técnica dedicada e retoma do
ledger gravado em `.dscode/stabilize/`; uma execução interrompida continua de onde
parou. Um achado omitido do relatório permanece aberto. Achados
`preexisting-unrelated` ficam visíveis sem bloquear a convergência do trabalho
selecionado. Achados abertos de severidade `minor` permanecem visíveis como
pendências registradas e não bloqueiam a convergência; achados abertos `critical`
ou `major` bloqueiam. Melhorias opcionais (P3) não são achados e não exigem nova
rodada.

## Receita 8 — Diagnosticar antes de pedir ajuda

**Objetivo:** localizar a camada do problema com evidência local e um relatório
sem dados sensíveis.

**Pré-requisitos:** janela do DsCode aberta.

**Comandos usados:** `/status`, `/context`, `/turns`, `/report`,
`/spec-debug <spec-number>`, `/docs-status`, `/docs-search <query>`.

**Passos:**

1. `/status` — **resultado:** o status compacto de sessões, snapshots, índice, LLM, MCP e configurações é exibido.
2. `/context` — **resultado:** tokens, janela, cache, mensagens e custo do contexto atual são exibidos.
3. `/turns` — **resultado:** a tabela dos últimos turnos e o resumo do modelo auxiliar são exibidos.
4. `/report` — **resultado:** o relatório é publicado no transcript com os dados sensíveis ocultos; nenhum arquivo é alterado.
5. Se o problema for de uma spec: `/spec-debug <spec-number>` — **resultado:** roadmap, lock, execução, assurance, contrato e proof são exibidos sem alterar estado.
6. Se o problema for de documentação externa: `/docs-status` — **resultado:** a configuração e o estado do DocsSearch são exibidos.
7. Somente se o DocsSearch estiver configurado com chave Exa e modo diferente de `off`: `/docs-search <query>` — **resultado:** o pacote de evidências é exibido com a consulta e os resultados.

**Resultado esperado:** a camada afetada está identificada e há um relatório
sanitizado para compartilhar.

**Critério de conclusão:** é possível nomear a camada afetada — sessão, contexto,
modelo, spec ou busca documental — com a saída de um dos passos. O `/report`
aceita apenas os escopos `session` e `spec` e nunca publica dados sensíveis.

**Se não funcionar:** `/turns` exige ao menos um turno registrado e
`/docs-search` exige DocsSearch ativo. `/spec-debug` exige uma spec existente no
roadmap; ele é somente leitura.

## Autoridade

- Sintaxe, argumentos, pré-condições e resultados: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Aceitação de `/spec-test` com e sem identificador: `src/ui/core/spec-test.ts`.
- Política de entrega, pendências e certificação: `sdd-contrato/sdd-base.txt` e `sdd-contrato/sdd-fluxo.md`.
- Auditoria e certificação: `docs/spec-test.md`.
- Estabilização e ciclos: `docs/spec-stabilize.md`.
- Configuração de modelos e provedores: `docs/configuration.md`.
- Política de execução, custo e cache: `docs/execution-policy.md`.
- Relatórios de auditoria: `.dscode/reports/`.
- Ledger de estabilização: `.dscode/stabilize/`.
