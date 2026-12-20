# Manual de utilização — Jornadas

Este capítulo percorre as quatro etapas de uso do DsCode na ordem em que elas
aparecem para quem chega: preparar o acesso aos modelos, conversar e manter a
sessão, trabalhar com specs e diagnosticar o que aconteceu.

> Para escolher o caminho pelo seu objetivo, comece pelo [Guia de uso](guia.md). O
> passo a passo detalhado de cada objetivo está em
> [Receitas objetivas](receitas.md).

Cada jornada traz o ponto de partida, os passos em ordem e o resultado que você
deve ver na tela. Todo comando citado existe no catálogo e está publicado na
referência de comandos; a lista completa de argumentos fica lá.

## Jornada 1 — Primeiro uso

**Ponto de partida:** o DsCode está instalado, o terminal está aberto na raiz do
projeto e nenhum modelo foi cadastrado ainda.

1. **Abra o painel de modelos** — `/model`
   - **Pré-condição:** o terminal está aberto na raiz do projeto.
   - **Resultado:** o painel "Modelos do projeto" abre na aba **Modelos**, com as instâncias e as ações numeradas.
2. **Cadastre um modelo** — escolha **Adicionar modelo** no painel
   - **Pré-condição:** o painel de `/model` está aberto.
   - **Resultado:** o fluxo de cadastro (nuvem, OpenRouter ou endpoint local) guia pelas opções, testa a conexão e grava a credencial cifrada em `.dscode/settings.json`.
3. **Escolha (ou troque) o modelo padrão** — ação **Trocar modelo padrão** no painel `/model`
   - **Pré-condição:** existir ao menos uma instância cadastrada.
   - **Resultado:** o modelo indicado passa a ser o padrão e a escolha aparece no transcript.
4. **Ajuste as preferências do projeto** — `/settings`
   - **Pré-condição:** o terminal está aberto na raiz do projeto.
   - **Resultado:** a central de configurações abre e a alteração escolhida é aplicada.
5. **Confira o custo acumulado** — `/budget`
   - **Pré-condição:** o terminal está aberto na raiz do projeto.
   - **Resultado:** o resumo de custos acumulados do projeto é exibido a partir de `.dscode/budget.md`.

O custo por chamada não é estimado aqui; quando o valor é desconhecido, ele
permanece desconhecido.

**Categorias cobertas nesta jornada:** `models`, `system`.

## Jornada 2 — Conversa e sessão

**Ponto de partida:** o modelo padrão já está definido (Jornada 1) e você tem uma
janela do DsCode aberta. A memória de conversas do projeto já existe, mas pode
estar vazia.

1. **Abra uma conversa nova** — `/new`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** uma conversa nova é iniciada e as mensagens seguintes passam a ser publicadas nela.
2. **Retome uma conversa anterior** — `/resume`
   - **Pré-condição:** existir ao menos uma conversa salva na memória do projeto.
   - **Resultado:** o seletor de conversas anteriores é exibido e a conversa escolhida passa a ser a ativa.
3. **Volte para a conversa ativa** — `/continue`
   - **Pré-condição:** haver uma conversa ativa ou uma conversa anterior disponível.
   - **Resultado:** a conversa ativa é retomada; quando não há uma, o seletor de conversas anteriores é exibido.
4. **Guarde o rascunho que está no prompt** — `/stash-save`
   - **Pré-condição:** haver texto digitado no campo de prompt.
   - **Resultado:** o rascunho atual é guardado e o campo é liberado.
5. **Desfaça até um ponto anterior** — `/undo`
   - **Pré-condição:** haver um ponto de restauração ou turno anterior elegível.
   - **Resultado:** o ponto escolhido é aplicado e o transcript informa o que foi revertido.
6. **Registre uma nota com prazo** — `/notes-add <text> --deadline`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** a nota é criada com id curto e exibida com prazo, tags e spec quando informados.
7. **Liste as notas atrasadas** — `/notes --overdue`
   - **Pré-condição:** existir ao menos uma nota registrada no projeto.
   - **Resultado:** as notas são listadas conforme os filtros de status, atraso ou spec.
8. **Atualize o status de uma nota** — `/notes-status <id> <status>`
   - **Pré-condição:** nota existente com o id indicado.
   - **Resultado:** o status da nota é alterado e a mudança é exibida.

**Categorias cobertas nesta jornada:** `session`, `notes`.

## Jornada 3 — Trabalho dirigido por spec

**Ponto de partida:** o modelo padrão está definido (Jornada 1). A estrutura SDD
do projeto ainda pode não existir: o primeiro passo desta jornada a cria.

1. **Crie a estrutura SDD do projeto** — `/spec-init`
   - **Pré-condição:** o terminal está aberto na raiz do projeto.
   - **Resultado:** a estrutura SDD é criada com vision, arch, roadmap, ADR e lessons, e o `AGENTS.md` é preparado.
2. **Planeje as specs no roadmap** — `/spec-plan`
   - **Pré-condição:** estrutura SDD inicializada por `/spec-init`.
   - **Resultado:** o roadmap é atualizado com as specs planejadas e a visão é alinhada ao resultado.
3. **Escreva os documentos da spec** — `/spec-new <spec-number>`
   - **Pré-condição:** estrutura SDD inicializada e spec registrada no roadmap.
   - **Resultado:** os documentos de requisitos, design e tarefas da spec são criados e validados.
4. **Entregue a spec** — `/spec-pipe <spec-number>[,<spec-number>...]`
   - **Pré-condição:** spec registrada no roadmap e acessível em ordem canônica.
   - **Resultado:** a spec percorre `spec-new` e `spec-implement` e o resultado final descreve a entrega.
5. **Acompanhe o estado da spec** — `/spec-status [spec-number]`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** o status detalhado da spec indicada ou de todas é exibido.
6. **Veja todas as specs do roadmap** — `/spec-list`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** todas as specs são listadas com o status do roadmap.
7. **Verifique as ferramentas externas conectadas** — `/mcp`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** o status dos servidores MCP e das ferramentas disponíveis é exibido.
8. **Confira as stacks ativas do projeto** — `/stack-list`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** as stacks de tecnologia ativas são listadas com a origem da ativação.

`/init` não inicializa o SDD: ele pede ao modelo para criar ou atualizar o
`AGENTS.md` do repositório como guia de contribuição. Para inicializar o SDD, use
`/spec-init`.

**Categorias cobertas nesta jornada:** `spec`, `project`.

## Jornada 4 — Diagnóstico

**Ponto de partida:** você já usou o DsCode e algo precisa ser explicado — o
contexto cresceu, uma execução falhou, a documentação externa não respondeu ou
uma spec parou no meio.

1. **Veja o estado compacto do ambiente** — `/status`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** o status compacto de sessões, snapshots, índice, LLM, MCP e configurações é exibido.
2. **Meça o contexto atual** — `/context`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** tokens, janela, cache, mensagens e custo do contexto atual são exibidos.
3. **Revise os últimos turnos** — `/turns`
   - **Pré-condição:** existir ao menos um turno registrado na conversa ativa.
   - **Resultado:** a tabela dos últimos turnos é exibida e, em seguida, um resumo gerado por modelo auxiliar.
4. **Gere um relatório sem dados sensíveis** — `/report`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** o relatório de sessão ou de spec é gerado e exibido com os dados sensíveis ocultos.
5. **Abra o painel de assurance de uma spec** — `/assurance <specId>`
   - **Pré-condição:** assurance da spec gerado por `/spec-new`.
   - **Resultado:** o painel de assurance da spec é exibido com o estado de completion e as evidências.
6. **Verifique o estado da busca documental** — `/docs-status`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** a configuração e o estado atual do DocsSearch são exibidos.
7. **Consulte a documentação externa** — `/docs-search <query>`
   - **Pré-condição:** DocsSearch configurado com chave Exa e modo diferente de `off`.
   - **Resultado:** o pacote de evidências da busca documental é exibido com a consulta e os resultados.
8. **Faça o tour guiado pelo pipeline** — `/quickstart`
   - **Pré-condição:** a janela do DsCode está aberta.
   - **Resultado:** o tour interativo pelo pipeline SDD é apresentado no chat.

**Categorias cobertas nesta jornada:** `diagnostics`, `docs`.

## Autoridade

- Sintaxe, argumentos, pré-condições, resultados e disponibilidade de cada comando: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Vocabulário de categorias usado nas linhas de cobertura: `TUI_COMMAND_CATEGORIES`, em `src/ui/core/tui-command-catalog.ts`.
- Configuração de modelos, provedores e instâncias: `docs/configuration.md`.
- Política de execução, custo e cache: `docs/execution-policy.md`.
- Relatório de sessão sem dados sensíveis: `/report`; mascaramento em `src/common/sensitive-data.ts`.
