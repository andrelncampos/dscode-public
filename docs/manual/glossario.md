# Manual de utilização — Glossário

Este capítulo explica os termos usados nos demais capítulos. Cada linha diz o que
o termo significa e onde o comportamento é definido. Os termos estão em ordem
alfabética; nomes de comando, status, resultados e classificações aparecem com a
mesma grafia nas duas edições do manual.

| Termo | Definição | Autoridade |
| --- | --- | --- |
| **Achado (finding)** | Problema observado pela auditoria ou pela estabilização, com identificação, requisito afetado, severidade, evidência e recomendação. | `docs/spec-test.md`, `docs/spec-stabilize.md` |
| **`audited`** | Status do roadmap que indica certificação vigente concedida por um `/spec-test` explícito. Nunca é inferido de checkmarks ou de uma entrega. | `management/roadmap.md` |
| **`BLOCKED`** | Resultado terminal de entrega ou de estabilização causado por um impedimento obrigatório. | `docs/manual/delivery-first.md` |
| **Cache** | Reuso de conteúdo já processado pelo provedor. O reuso observado é uma métrica, nunca uma condição de execução. | `/context`, `docs/execution-policy.md` |
| **Certificação** | Ato separado e explícito que concede `audited` quando a conformidade é comprovada integralmente. Só o `/spec-test` certifica. | `docs/spec-test.md` |
| **Ciclo** | Uma rodada de investigação e correção da estabilização, numerada pelo runtime. | `/spec-stabilize` |
| **`COMPLETED`** | Resultado de entrega em que todas as tarefas foram implementadas e registradas, sem pendências. | `docs/manual/delivery-first.md` |
| **`COMPLETED_WITH_WARNINGS`** | Resultado de entrega em que o trabalho foi entregue, com pendências, verificações omitidas ou tarefas inacabadas identificadas. | `docs/manual/delivery-first.md` |
| **Contexto** | O conjunto de mensagens e material enviado ao modelo em uma chamada. | `/context` |
| **Convergência** | Condição em que não resta achado relevante aberto ao fim do orçamento de ciclos. `CONVERGED` não é `audited`. | `/spec-stabilize` |
| **Critério de conclusão** | A evidência objetiva de que uma receita terminou. | `docs/manual/receitas.md` |
| **Dependência** | Restrição operacional declarada na seção da tarefa (`**Depends on:** <ids>`) ou pelo contrato legado `## Task Order`. A ordem numérica é a ordem preferida, nunca uma dependência implícita. | Seções da tarefa em `task.md` |
| **DocsSearch** | Busca de documentação externa. Exige chave Exa e modo diferente de `off`. | `/docs-status`, `/docs-search` |
| **Entrega (delivery)** | Resultado de uma invocação de implementação: o trabalho executado e registrado, com as pendências identificadas. Entregar não é certificar. | `docs/manual/delivery-first.md` |
| **Entrega primeiro (delivery first)** | Política única das invocações de implementação: implementar, validar de forma proporcional, registrar o executado e devolver o trabalho, sem exigir certificação e sem tratar falha funcional como veto. | `docs/manual/delivery-first.md` |
| **Estabilização** | Revisão de engenharia explícita que investiga a implementação entregue e resolve problemas pela causa raiz, por refutação ou por verificação. Pode alterar código; nunca certifica. | `docs/spec-stabilize.md` |
| **Evidência** | Saída real de uma execução que sustenta um veredito: comando, código de saída, teste, arquivo criado. | Relatórios e estado de execução |
| **Impedimento obrigatório** | Condição que interrompe o fluxo: violação de segurança, permissão ou isolamento; escape de diretório; corrupção de estado persistido; runtime inutilizável; cancelamento explícito seu; falha de integridade que torne inseguro continuar. | `docs/manual/delivery-first.md` |
| **`implemented`** | Status do roadmap em que as tarefas efetivamente executadas foram registradas. Não significa que uma suíte de qualidade passou. | `management/roadmap.md` |
| **`in-progress`** | Status do roadmap que indica execução em andamento. | `management/roadmap.md` |
| **Instância** | Uma ocorrência de modelo cadastrada na configuração do projeto. | `/model` (aba **Modelos**) |
| **Invocação** | Uma execução de um comando. A origem da invocação escolhe a orquestração, nunca o rigor. | `docs/manual/delivery-first.md` |
| **Lacuna de verificação** | Ponto que ainda precisa de verificação antes de ser considerado resolvido; fechá-la exige evidência. | `/spec-stabilize` |
| **Ledger de estabilização** | Registro persistido de uma execução de estabilização, usado para retomar e comparar achados entre ciclos. | `.dscode/stabilize/` |
| **`missing-expected-files`** | Classe de um arquivo declarado pela tarefa e não criado. É falha de integridade estrutural e nunca é rebaixada a pendência. | Estado da execução da tarefa |
| **Modelo padrão** | O modelo usado nas chamadas quando nenhum outro é escolhido. | `/model` (ação **Trocar modelo padrão**) |
| **`not-applicable`** | Fato registrado quando o bundle de qualidade, a suíte direcionada ou os `validationCommands` não fazem parte da invocação de implementação. | Evidência da tarefa |
| **Nota** | Registro curto com id, prazo, tags e spec opcionais, criado por `/notes-add`. | `/notes`, `/notes-add`, `/notes-status` |
| **Orçamento de ciclos** | Teto de ciclos de uma invocação de estabilização: 3 por padrão, até 6 com `--cycles N`. É um teto, nunca um mínimo. | `/spec-stabilize` |
| **Ordem canônica do roadmap** | A ordem em que as linhas das specs aparecem no roadmap. Seleções múltiplas e intervalos `..` são resolvidos nessa ordem, nunca por comparação lexicográfica. | `management/roadmap.md` |
| **`paused-resumable`** | Estado operacional de uma invocação que pode retomar do ponto persistido. Não é status do roadmap nem certificação. | Invocações interrompidas |
| **Pendência (pending item)** | Problema diagnosticado e registrado dentro da invocação, que não interrompe o fluxo. Uma pendência nunca vira aprovação. | `docs/manual/delivery-first.md` |
| **`planned`** | Status do roadmap de uma spec planejada cujos documentos ainda não foram escritos. | `management/roadmap.md` |
| **Preço** | Valor publicado para um modelo. É informação para o humano e nunca condição de execução. | `/model`, `docs/execution-policy.md` |
| **Provedor (provider)** | A origem de modelos configurada no projeto. | `/model` (aba **Modelos**) |
| **Receita** | Capítulo do manual que executa um objetivo de ponta a ponta, com pré-requisitos, passos, critério de conclusão e o que fazer se não funcionar. | `docs/manual/receitas.md` |
| **Referência de comandos** | Fonte normativa de sintaxe, argumentos, pré-condições, resultados e disponibilidade de cada comando. | `src/ui/core/command-reference/command-reference-corpus.ts` |
| **Refutação** | Fechar uma suspeita sem alterar código, com evidência de que o defeito não existe. | `/spec-stabilize` |
| **Relatório de auditoria** | Relatório estruturado de uma auditoria, publicado em JSON e Markdown. Uma auditoria com achados é uma execução bem-sucedida da ferramenta. | `.dscode/reports/spec-test-<spec>-<timestamp>.json` e `.md` |
| **Reserva (reservation)** | Registro de que um verificador não conseguiu comprovar um critério. Não reabre a tarefa, não bloqueia a próxima tarefa elegível e aparece na evidência. | `docs/manual/delivery-first.md` |
| **Resultado terminal** | Resultado ao fim de uma entrega (`COMPLETED`, `COMPLETED_WITH_WARNINGS` ou `BLOCKED`) ou de uma estabilização (`CONVERGED`, `PARTIAL`, `STALLED`, `INTERRUPTED` ou `BLOCKED`). Nenhum deles concede `audited`. | `/spec-pipe`, `/spec-implement`, `/spec-stabilize` |
| **Roadmap** | Índice de specs do projeto e fonte de verdade do status de cada uma. | `management/roadmap.md` |
| **Sessão** | Execução corrente do DsCode na TUI. | `/status` |
| **Snapshot** | Cópia de estado usada para desfazer e contabilizada no status compacto. | `/status`, `/undo` |
| **Spec** | Unidade de trabalho dirigida por documentos, identificada por número e nome, com requisitos, design e tarefas. Seu estado é lido do roadmap. | `management/specs/<número>-<nome>/`, `management/roadmap.md` |
| **Stash** | Rascunho do prompt guardado ao terminar o texto com `/stash-save`, que libera o campo. | `/stash-save`, `/stash-list` |
| **Tarefa (task)** | Menor unidade executável declarada em `task.md`, com os arquivos e as validações que ela própria declara. | `management/specs/<número>-<nome>/task.md` |
| **Transcript** | Registro visível da conversa na TUI, onde os comandos publicam os resultados. | Janela do DsCode |
| **Turno** | Uma mensagem do usuário e a resposta correspondente, com as chamadas de ferramenta associadas. | `/turns`, `/context` |
| **Veredito** | Resultado terminal de uma estabilização. É resultado do comando, não estado do roadmap. | `/spec-stabilize` |
| **`verified`** | Status do roadmap de uma spec cujos documentos foram escritos e validados. | `management/roadmap.md` |

## Autoridade

- Política de implementação, entrega e certificação: `sdd-contrato/sdd-base.txt` e `sdd-contrato/sdd-fluxo.md`.
- Autoridade executável dos estágios: `src/sdd/stage-contracts.ts`.
- Fluxo, responsabilidades e resultados dos comandos: `AGENTS.md`.
- Status de cada spec: `management/roadmap.md`.
- Sintaxe, argumentos, pré-condições e resultados: `src/ui/core/command-reference/command-reference-corpus.ts`.
- Vocabulário de categorias: `TUI_COMMAND_CATEGORIES`, em `src/ui/core/tui-command-catalog.ts`.
- Auditoria e certificação: `docs/spec-test.md`.
- Estabilização e ciclos: `docs/spec-stabilize.md`.
- Política de execução, custo e cache: `docs/execution-policy.md`.
- Relatórios de auditoria: `.dscode/reports/`.
- Ledger de estabilização: `.dscode/stabilize/`.
- Memória de conversas: `.dscode/memory/`.
