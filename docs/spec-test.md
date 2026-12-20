# Auditoria com `/spec-test` — guia v21

> **v21 ativa e ADR-033:** `/spec-test` é um **auditor diagnóstico independente**, executado **somente sob solicitação explícita**. Ele avalia a implementação existente, executa as verificações aplicáveis e produz um relatório estruturado. Não corrige código, não reabre tarefas e não executa reparos automáticos. `audited` só é concedido quando a conformidade é comprovada integralmente.

`/spec-test` possui duas formas, com finalidades distintas:

```text
/spec-test              → validação de projeto descoberta pelas stacks
/spec-test <specNumber> → auditoria diagnóstica da spec
```

Sem argumento, o comando descobre as stacks do projeto e executa o contrato de validação canônico declarado pelo próprio projeto. Com um número de spec, ele audita a implementação existente e é o único dono de `implemented → audited`. Quando a auditoria encontra problemas, o estado permanece `implemented`, o diagnóstico é persistido e nenhuma tarefa é reaberta; o `/spec-pipe` continua livre para entregar trabalho independente.

## Validação de projeto por stacks

| Stacks detectadas    | Provider          | Precedência                                                                                                                |
| -------------------- | ----------------- | -------------------------------------------------------------------------------------------------------------------------- |
| TypeScript e Node.js | `typescript-node` | script `test:full`, depois `test`; gerenciador declarado em `packageManager`, depois lockfile inequívoco                   |
| Go                   | `go`              | módulos de `go.work` seguros e ordenados; caso contrário, módulo único com `go test -mod=readonly ./...` quando compatível |
| Java                 | `java`            | Maven ou Gradle inequívoco; wrapper da plataforma antes da instalação global; task/goal `test`                             |
| Rust                 | `rust`            | comportamento padrão de `cargo test`, com `--locked` quando há lockfile                                                    |

TypeScript e Node.js são deduplicados em uma única execução. Stacks informativas continuam visíveis, mas não geram indisponibilidade. Deno ainda não é suportado.

## Auditoria diagnóstica

A auditoria reutiliza as autoridades existentes — gate runner, critérios de aceitação, Assurance e evidência determinística — sem criar um segundo verificador. Cada achado registra:

- identificador estável;
- spec de origem e requisito afetado;
- categoria: defeito funcional comprovado (`implementation-defect`, observado por compilador/linter/build), falha de teste (`test-failure`, comando de teste executado), divergência entre critério e implementação (`criterion-divergence`), evidência insuficiente (`insufficient-evidence`), problema de segurança ou divergência documental, além de falha do próprio verificador (`verifier-failure`);
- severidade e status (`proven`, `suspected` ou `unverifiable`);
- arquivos e símbolos envolvidos;
- comportamento observado e comportamento esperado;
- evidência reproduzível: para falhas de comando, provedor, comando, exit code e signal reais, trecho final do output (o mais relevante), truncamento declarado explicitamente e caminhos de log persistido quando o próprio output os nomear;
- recomendação técnica objetiva.

A classificação operacional P0–P3 do `AGENTS.md` ("Operational sufficiency, evidence and closure"), quando aplicada a um achado, orienta o esforço de engenharia e **não** altera os critérios de certificação: requisito obrigatório não atendido ou não comprovado mantém a spec em `implemented`, qualquer que seja a severidade operacional. A auditoria continua estritamente diagnóstica e não corrige código.

Um mesmo gate aparece em ambas as projeções (`GATE-x` e `x`); a identidade canônica é normalizada pela mesma política da certificação, então uma falha produz um único achado com todas as evidências. Uma falha textual não se converte automaticamente em defeito da implementação, e uma falha global de validação não é atribuída a um requisito específico sem nexo causal — o achado nomeia a causa compartilhada. Constraints exigidas e não comprovadas são individualizadas a partir do contrato e do estado da Assurance, preservando a distinção entre `satisfied` histórico e a verificação da execução atual.

Ausência de evidência nunca é aprovação. O relatório é gravado em `.dscode/reports/spec-test-<spec>-<timestamp>.json` e `.md` pelo mesmo mecanismo de artefatos usado por `/report`, com manifesto como único marcador de commit. Só relatórios confirmados pelo manifesto — identidade, tipo e caminhos correspondentes — são consumidos. Os achados persistidos são limitados a 200 por relatório; quando houver mais, o relatório registra o total observado e o truncamento de forma estruturada, e achado omitido nunca é conformidade. Ele é autossuficiente e pode ser consumido pelo `/spec-plan` em outra sessão: o planejamento revalida cada achado contra o código atual, descarta evidência obsoleta e só então planeja specs corretivas. Nenhuma spec é criada automaticamente e o roadmap não é escrito pela auditoria.

## Estados do resultado

| Estado         | Significado                                                                      | Roadmap                                  |
| -------------- | -------------------------------------------------------------------------------- | ---------------------------------------- |
| Certificada    | auditoria executada e conformidade integral comprovada                           | `implemented → audited`                  |
| Com achados    | auditoria executada e encontrou problemas                                        | `implemented` preservado                 |
| Inconclusiva   | auditoria executada sem evidência suficiente para concluir                       | `implemented` preservado                 |
| Não executada  | a auditoria não chegou a começar                                                 | inalterado                               |
| Já certificada | certificação anterior verificada e reutilizada; nenhuma auditoria nova executada | `audited` preservado, sem novo relatório |

Uma auditoria com achados é uma execução bem-sucedida da ferramenta; ela não é falha de execução nem autoriza reparo automático. Uma execução sobre uma spec já `audited` reutiliza a certificação anterior: nenhum gate roda de novo, nenhum relatório novo é criado e o resultado é `already-certified`. Nenhum estado concede `audited` sem aprovação real.

## Recibos terminais

Uma execução iniciada de `/spec-test <specNumber>` que não grava uma nova certificação — porque foi recusada ou porque reutilizou uma certificação anterior — termina com exatamente um dos recibos abaixo, cada um nomeando o fato observável que o produziu:

| Recibo | Condição |
| --- | --- |
| `already-completed` | A spec já convergiu (`roadmap=audited` e Assurance `completed`) e a prova persistida foi revalidada contra o contrato e a política atuais; a certificação anterior é reutilizada com zero gates e zero mutações. Se a prova não for revalidável, o mesmo recibo é devolvido com `certification-reuse-refused` e nenhum gate roda. |
| `cancelled` | O usuário cancelou a auditoria. Um sinal já abortado na entrada não adquire lease, não faz preflight, não executa gate nem grava intenção; um aborto observado depois dos gates, mas antes do commit, também não grava certificação. O cancelamento do usuário aparece sempre como `cancelled`, nunca como `lease-lost`. |
| `completion-not-available` | Não existe contrato de Assurance para a spec; a transação falha fechada antes de qualquer mutação e não cria estado padrão. |
| `corrupt-execution-state` | Sob o lease, a inspeção do estado de execução falhou ou existe artefato corrompido bloqueante para a spec; a transação não prossegue e nenhuma certificação é gravada. |
| `lease-lost` | O lease da spec foi perdido durante a execução ou na guarda imediatamente anterior ao commit; depois da perda não há mutação nem certificação. Este recibo nomeia exclusivamente a perda de lease. |
| `not-eligible` | Uma precondição de elegibilidade recusa a auditoria: continuidade da política de validação confiável, precondição de Assurance, estado pós-gate diferente de `testing`, proof atual ausente ou incompleta, documentos, ledger, journal ou workspace alterados durante a execução, ou gates e critérios de certificação recusados. Nada é certificado. |
| `pending-commit-blocked` | A recuperação de commit pendente sob o lease falhou, lançou erro ou deixou uma execução pendente da spec; a transação é bloqueada antes de criar uma nova intenção. |
| `roadmap-outcome-unknown` | O status do roadmap não pôde ser lido de forma estrita; a transação falha fechada porque o desfecho da transição não pode ser determinado com segurança. |
| `spec-locked` | Outra execução detém o lease da spec; o `/spec-test` não roda concorrentemente, não adquire lease e não executa gate. |
| `testing-transition-failed` | A transição estrita da Assurance para `testing` foi recusada; o diagnóstico nomeia o estado observado, o estado exigido e o dono da retomada, e nenhum gate roda. |

O conjunto é fechado: esta entrega não cria recibo novo e os dez valores acima são o vocabulário completo dos recibos terminais de recusa e reutilização do `/spec-test`.

## Auditoria por spec

`/spec-test <specNumber>` opera dentro do fluxo de completion da spec. A reconciliação documental da auditoria é sempre somente leitura: nenhuma flag reativa reparo de documentos, código ou contrato dentro do `/spec-test`. O adapter executa os gates necessários, registra a evidência e só permite a completion quando a Assurance e a proof atual vinculada ao contrato comprovam o resultado. Um roadmap `audited`, isoladamente, não autoriza completion. Quando a auditoria recusa ou encontra achados, o roadmap permanece `implemented` e o relatório é persistido.

### Escopo dos testes de certificação

A certificação usa uma autoridade de seleção própria: os testes **declarados** pela spec mais os testes **alcançados** pelos arquivos efetivamente alterados. A expansão percorre o grafo reverso de imports com controle de ciclos e orçamento explícito (4.000 nós por arquivo, 400 testes por arquivo, 400 por spec).

A análise de impacto observa e não decide: o resultado traz `coverage` (`complete`, `partial` ou `unknown`) e `provenance`, que nomeia por KIND cada entrada que explica a observação (por exemplo, `enumeration-limit` e `read-failure`).

Enumeração interrompida nunca certifica o que não foi enumerado **e não é executada como se tivesse sido**: os testes alcançados depois de um teto vão para `undeterminedFiles`, que é reportado e nunca entra no conjunto executável. O escopo separa, portanto, três coisas que antes vinham numa lista só — o que o contrato **declara**, o que a análise conseguiu **enumerar por completo** e o que foi apenas **alcançado**; só os dois primeiros formam o conjunto executável, e o terceiro é reportado.

A validação **diagnóstica** proporcional pode executar os arquivos **conhecidos** mesmo sob cobertura `partial`/`unknown`, desde que o resultado nomeie a cobertura em que rodou; isso não certifica a superfície não enumerada e nunca escala automaticamente para `test:full`. A **certificação** continua consumindo obrigações vinculadas (`decideCertification`): um gap de cobertura não cria obrigação, não invalida uma prova válida e não supre uma prova ausente. Testes declarados pelo contrato sobrevivem ao limite de enumeração — o limite corta o que foi apenas alcançado, nunca o que foi declarado.

O `/spec-pipe` não executa essa seleção nem o conjunto escopado: ele entrega a implementação. A certificação é um ato explícito do `/spec-test`, que reutiliza a autoridade de seleção quando é executado.

Um plano **selecionado** é a única autoridade de escopo. Cada adaptador declara, junto com o comando, o **vínculo estruturado** que ele executa: quais arquivos selecionados aquele comando cobre e em que granularidade real (`file`, `package` ou `project`). Comandos preparatórios (por exemplo `dotnet restore`) não executam teste e não contam como cobertura. Antes de qualquer spawn, o executor verifica que todo comando de teste tem vínculo, que nenhum comando amplia a seleção (`.`/`./...`/`--all`) e que a união dos vínculos cobre todos os arquivos do plano. Em projeto misto, o registry encaminha cada arquivo ao adaptador que o declara e prova a cobertura do conjunto antes da execução. Quando falta vínculo — um `pytest` sem alvo, um alvo de Makefile opaco, um arquivo .NET sem projeto mapeável, um arquivo que nenhum adaptador declara — o resultado é `scope-unsupported` **antes de qualquer spawn**, e o comando mais amplo nunca roda apresentado como escopo selecionado. O campo legado `scopedTestFiles` é derivado do plano e nunca o sobrepõe. Um plano `full` continua largo por decisão.

### Recusa de unidade inteira (Go e .NET)

Os runners de Go e .NET executam apenas a unidade inteira — pacote Go e projeto .NET — e não conseguem endereçar um arquivo selecionado. Sob plano `selected`, os dois provedores resolvem em `available: false` com `reason: "scope-unsupported"` e `details.cause: "unit-wide-runner-cannot-address-selected-files"`, decidido pelo próprio plano antes de resolver raiz, executável ou manifesto e antes de qualquer spawn. Nenhum comando é emitido: não há binding de granularidade de pacote no Go nem a família de comandos escopada por projeto no .NET, incluindo `restore`. Um plano `full` explícito continua produzindo a receita ampla e um plano `none` continua executando zero subprocessos.

Sob plano `selected`, o adaptador Node só credita uma invocação cuja implementação ele reconhece: a identidade gerada no build cobre o runner, os módulos que controlam seleção e disparo e o worker de observação (`run-tests.mjs`, `test-runner-core.mjs`, `test-suites.mjs`, `test-affected.mjs`, `test-observation-worker.mjs`). Caminho, argv e `cwd` validados montam a receita; um arquivo no caminho canônico com marcadores copiados é outra implementação e é recusado. Argumentos extras (`--list`, `--file=` fixo, `--mode=`, `--filter=`), hooks `pre`/`post` e `script-shell` no `.npmrc` do projeto resolvem em `scope-unsupported` antes do primeiro subprocesso. Quando reconhecida, a invocação é executada **diretamente** — executável Node resolvido, runner verificado e argumentos derivados de `plan.files` —, sem o shell de scripts do gerenciador, de modo que configuração de usuário ou global do npm não fica no caminho da execução. O ambiente de validação não herda `NODE_OPTIONS`: um preload herdado não imprime resultado nem encerra antes do runner. Os arquivos escopados são agrupados em uma única invocação (orçamento de 6.000 caracteres por linha, dividido em lotes). O caminho nativo `node --test <arquivo>` continua elegível por arquivo quando o projeto não declara `test:single`. A certificação só aceita `passed` quando o executor coleta, na origem (coordenador que cria e encerra os workers), os eventos estruturados por arquivo antes da sanitização e do primeiro recorte de captura — inclusive o evento de carregamento emitido pelo worker quando o arquivo de teste é realmente importado, de modo que sair com código 0 antes de carregar o teste nunca produz `PASS` — e eles cobrem exatamente `plan.files`; o stdout fica como diagnóstico. Observação ausente, incompleta ou com arquivo extra — inclusive caminho com espaço — mantém o exit code e a contagem planejada como fatos, mas impede `passed` e registra a insuficiência. Um plano `full` explícito continua amplo e `none` executa zero subprocessos. A evidência atravessa o backend e o gate: `ValidationExecutionResult` e o adaptador de execução carregam `fileEvents`, de modo que o mesmo lote é aprovado pelo executor direto e sob `trusted-local`; backend que não produz a observação exigida não resulta em `passed`. a evidência viaja por IPC assinado, e nenhum arquivo temporário existe no caminho certificável. A prova do loader resolve a entrada `import` que o worker realmente carrega e a vincula à versão que o lockfile fixa; divergência entre a instalação e o lock recusa o plano com causa própria. A conclusão é observada dentro do worker: ele executa `node:test.run({ files: [alvo], isolation: "none" })` e só ao fim do run envia, por IPC, um terminal assinado com HMAC-SHA-256 usando a chave que o coordenador gerou e entregou uma única vez; sair com código 0 antes do fim — inclusive após `process.emit("beforeExit")` — não produz terminal, e mensagem forjada é descartada. O coordenador só credita `PASS` após verificar a assinatura e observar a saída bem-sucedida do filho, e a mesma observação atravessa o executor e `trusted-local`. Certificações recusadas são persistidas como registro terminal em `.dscode/sdd-executions/`.

### Prova de observação (revisão 2)

Um arquivo só é creditado quando o worker de observação emite, ao fim do próprio stream, **um único** `test:summary` global assinado. As contagens vêm desse resumo autenticado — nunca de um exit code nem de uma linha impressa. `cases` existe apenas em `PASS`/`FAIL`; um arquivo que imprime `# tests 999` e sai com 0 produz `NO_EXECUTION` e nenhuma contagem.

A origem de cada caso é observada em `test:enqueue`, `test:pass` e `test:fail` e comparada com o plano. Uma origem `*.test.{js,cjs,mjs,ts,tsx,cts,mts}` fora do plano é `extra` e reprova o arquivo; um helper sem esse sufixo pode registrar casos compartilhados sem virar `extra`.

A chave HMAC é gerada pelo executor/coordenador e entregue **uma vez**, por IPC, depois de `ready`; ela nunca aparece em ambiente, argv ou arquivo. O ambiente do worker remove `NODE_OPTIONS`, `NODE_TEST_CONTEXT` e as variáveis `DSCODE_OBSERVATION_*`, de modo que um preload injetado não fala antes do observador.

O terminal é vinculado à revisão, ao `executionId`, ao comando, ao lote, à rota e ao(s) alvo(s). A primeira violação autenticada de vínculo, fase ou unicidade — inclusive um `ready` repetido — invalida a prova daquele filho. Terminal ausente, terminal inválido ou coleta forçada produzem `NO_EXECUTION` com exit code e sinal brutos preservados; timeout e cancelamento mantêm a classificação real. Cada envelope é limitado a 16 KiB; identidades e caminhos viajam intactos, o nome da falha é limitado a 240 caracteres e a asserção a 400, com segredos mascarados **antes** da assinatura. O log de falha grava a primeira falha efetiva (ignorando `todo`/`skip`) em bloco estruturado antes do tail, integralmente mascarado.

Limitação atual, ainda fora desta prova: as rotas nativas (`node --test`) e `full` opaco podem ser creditadas indevidamente; um loader adulterado não é recusado por hash antes do efeito. Ambos são trabalho do bloco seguinte e não são apresentados como conformidade.

### Pré-voo dos alvos selecionados

Antes de emitir qualquer comando, o adaptador Node resolve **todos** os alvos declarados pelo plano: normaliza separadores e o prefixo `./`, preserva a grafia declarada e resolve a identidade real confinada ao projeto. Caminho absoluto, segmento `..`, alvo inexistente, alvo não regular, link que escapa da raiz e dois nomes distintos para a mesma identidade real (`duplicate-real-target`) invalidam a seleção inteira com `scope-unsupported` e zero comandos. Um link interno único mantém o nome declarado no argv e reporta o destino real, sem vazá-lo para a linha de comando.

O descritor de observação viaja **por comando** na receita: `transport: "ipc"`, `revision: 2`, rota `canonical | native`, escopo `selected | full`, `commandId`, `batchId` e os pares `{ declared, real }`. O executor abre IPC apenas para um comando que o carrega e só aceita registros desses alvos; o terminal precisa fechar exatamente o conjunto esperado. Comando sem descritor — inclusive um script do projeto — não abre canal e não produz prova.

## Resultados e segurança

`unavailable` significa que o DsCode não encontrou evidência suficiente e segura para escolher um comando, encontrou ferramentas conflitantes, ou a ferramenta exigida não está disponível. Esse resultado não é uma falha dos testes do projeto e inclui um motivo acionável.

Antes de iniciar cada processo de validação do projeto, a interface mostra o comando e os riscos. Os comandos podem executar código do projeto e as próprias ferramentas podem baixar dependências, plugins ou distribuições de wrapper. O DsCode nunca executa um comando separado de instalação, não cria wrappers, não instala toolchains e não altera manifests por iniciativa própria.

A raiz, os manifests, os wrappers e os diretórios de trabalho são canonicalizados e precisam permanecer dentro do projeto. O subprocesso recebe um ambiente sanitizado sem credenciais do DsCode. A saída é sanitizada, transmitida incrementalmente e mantida em buffers limitados; truncamento é indicado no resultado.

## Cancelamento

Na forma sem argumento, `Esc` propaga o sinal de cancelamento pelo runner, providers e executor de validação de projeto; nenhum target posterior é iniciado após o cancelamento global. O DsCode tenta encerrar a árvore de processos dentro de um limite e registra o resultado do cleanup.

A arquitetura v21 encaminha o cancelamento explícito em `/spec-test <specNumber>` por **duas autoridades combinadas**: o sinal do chamador (`Esc`, o mesmo controlador de validação do TUI) e o canal de lease. O sinal combinado chega ao gate runner; após a perda do lease ou o cancelamento, a auditoria não realiza novas mutações persistentes e não escreve certificação. Se a ferramenta ainda estiver ativa, não iniciar operação externa duplicada; acompanhar via `/spec-debug <specNumber>`.

## Limitações

- Maven, Gradle, Cargo, Go e gerenciadores JavaScript ainda podem usar rede como parte de seu comportamento normal.
- A validação não interpreta arquivos de CI para inventar comandos.
- Builds que exigem ferramentas ausentes retornam `unavailable`; não há fallback por preferência do DsCode.
- O comando não substitui políticas de sandbox, revisão de código ou os gates de CI do projeto.

Para diagnosticar uma instalação, execute `dscode --self-check`. O check não interativo confirma assets e providers presentes no pacote npm, binário SEA ou pacote portátil.
