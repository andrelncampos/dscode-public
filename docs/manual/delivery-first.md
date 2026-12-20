# Manual de utilização — Fluxo Delivery-First

Este capítulo explica como o DsCode entrega trabalho dirigido por spec: a
implementação é o resultado do fluxo e a certificação é um ato separado,
solicitado por você quando quiser. A política é a mesma para `/spec-pipe` e para
`/spec-implement` direto; o que muda é a orquestração, nunca o rigor.

```text
/spec-plan
    ↓
/spec-pipe  =  /spec-new  →  /spec-implement  →  implemented
                                              ├─ /spec-stabilize (opcional)
                                              └─ /spec-test (explícito) → audited
```

## O que "entrega primeiro" significa

- Uma invocação de implementação implementa, valida de forma proporcional ao
  risco, registra o que executou e devolve o trabalho. Ela não certifica.
- `audited` nunca é inferido de uma entrega, de tarefas marcadas como concluídas
  ou de um relatório que não executou a auditoria.
- A ausência de certificação não impede a entrega e não reabre uma tarefa já
  concluída.
- Nenhuma invocação de implementação executa o bundle de qualidade do projeto, a
  suíte direcionada ou os comandos declarados pela tarefa como condição para
  avançar; o fato registrado é `not-applicable`.

## Quem faz o quê

| Comando | O que faz | Certifica? |
| --- | --- | --- |
| `/spec-plan` | Planeja o trabalho no roadmap, fora do pipe; pode partir de um relatório de auditoria | Não |
| `/spec-new` | Escreve requisitos, design e tarefas da spec | Não |
| `/spec-pipe` | Executa `spec-new → spec-implement` e entrega a implementação | Não |
| `/spec-implement` | Implementa, corrige e registra o estado das tarefas, com a mesma política | Não |
| `/spec-test` | Audita a implementação existente; é a única autoridade para `implemented → audited` | Só sob solicitação explícita |
| `/spec-stabilize` | Revisa e corrige a implementação entregue | Nunca |

`/spec-pipe` aceita uma spec, uma lista separada por vírgulas ou um intervalo
`<primeira>..<última>` na ordem do roadmap. Com várias specs, executa uma por vez
e termina com um único resultado sobre a seleção.

## Resultados terminais da entrega

| Resultado | O que significa | `audited`? |
| --- | --- | --- |
| `COMPLETED` | Todas as tarefas foram implementadas e registradas, sem pendências | Não |
| `COMPLETED_WITH_WARNINGS` | O trabalho foi entregue, com pendências, verificações omitidas ou tarefas inacabadas identificadas | Nunca |
| `BLOCKED` | Impedimento obrigatório: segurança, integridade, permissão, cancelamento ou runtime inutilizável | Não |

Numa seleção múltipla, o resultado é `BLOCKED` quando a invocação é cancelada,
quando alguma spec encontra um impedimento obrigatório ou quando nada é entregue.
O relatório nomeia cada spec que falhou, ficou bloqueada ou não foi executada.
Nenhum dos três resultados concede `audited`.

## O que interrompe e o que fica registrado

**Interrompe o fluxo (impedimento obrigatório):** violação de segurança,
permissão ou isolamento; escape de diretório; corrupção de estado persistido;
runtime inutilizável; cancelamento explícito seu; falha de integridade que torne
inseguro continuar.

**Fica registrado e o fluxo continua (pendência):** teste funcional que falha,
erro de `tsc`, lint ou formatação, critério textual não comprovado, divergência
documental, evidência de aceitação incompleta, inconsistência documental não
essencial, expectativa de teste desatualizada e divergência de escopo sem
violação de segurança.

Uma pendência nunca vira aprovação. O registro da tarefa descreve o trabalho que
existe e nomeia a obrigação não comprovada. Um arquivo que a tarefa declarou criar
e não criou é uma falha estrutural: não é rebaixada a pendência e interrompe o
fluxo.

## Tarefa concluída com reserva

Uma tarefa é `done` quando o trabalho que ela declara foi executado e registrado
— e não quando ele nunca foi tentado. Uma reserva registra que um verificador não
conseguiu comprovar um critério. Ela não reabre a tarefa, não bloqueia a próxima
tarefa elegível e aparece na evidência da tarefa e no relatório final. Quem decide
se a reserva é aceitável é a certificação, mais tarde; a implementação apenas a
registra com honestidade.

## Ordem e dependências

A ordem numérica das tarefas é a ordem preferida, nunca uma dependência
implícita. Uma tarefa só fica bloqueada por uma dependência declarada na própria
seção (`**Depends on:** <ids>`) ou pelo contrato legado `## Task Order`. Uma
tarefa sem dependência declarada continua elegível mesmo se outra tarefa falhou.

## Cadência de validação

- Durante o trabalho: checagens focadas e os testes diretamente ligados à
  mudança.
- Em qualquer invocação de implementação (`/spec-implement` direto ou
  `/spec-pipe`), o bundle de qualidade do projeto, a suíte direcionada e os
  `validationCommands` declarados pela tarefa não fazem parte da invocação
  (`not-applicable`). Nada é adiado e nada é recuperado no encerramento. Nenhuma
  configuração de projeto ou variável de ambiente reativa esse caminho.
- Os comandos de qualidade continuam disponíveis como ação explícita sua: CI,
  hook de pré-push e a auditoria `/spec-test`.

Um teste que falha não perde o sinal: o resultado é registrado e o trabalho
continua.

## Certificação separada

`/spec-test <spec>` roda somente quando você pede explicitamente. É o único dono
da transição `implemented → audited`: avalia a implementação existente, executa
as verificações aplicáveis, grava um relatório estruturado em
`.dscode/reports/spec-test-<spec>-<timestamp>.json` e `.md` e concede `audited`
somente quando a conformidade é comprovada integralmente.

A auditoria não corrige código, não altera specs ou contratos, não reabre tarefas
e não faz reparos automáticos. Encontrar problemas é um resultado normal da
ferramenta: a spec permanece `implemented` e o relatório é gravado. Uma spec já
`audited` reutiliza a certificação anterior, sem rodar gates nem gravar novo
relatório.

O relatório serve de insumo para `/spec-plan` em outra sessão: o planejamento
revalida cada achado contra o código atual, descarta evidência obsoleta e só então
planeja correções. A auditoria nunca cria uma spec nem escreve no roadmap.

## Estabilização

`/spec-stabilize [--cycles N] <seleção>` é opcional e só roda por solicitação
explícita. Ele investiga a implementação entregue, encontra problemas relevantes e
os resolve pela causa raiz, por refutação ou por verificação, até convergir ou
esgotar o orçamento de ciclos.

Não é preciso estabilizar toda spec entregue: use quando a spec for crítica ou
complexa, houver suspeita de defeito, ou antes de uma auditoria ou release
importante. Quando usar os dois, estabilize antes de auditar — o
[Guia de uso](guia.md) traz a tabela de decisão.

A invocação roda em sessão técnica dedicada, isolada da conversa, e retoma a
partir do ledger gravado em `.dscode/stabilize/`. O runtime controla o ciclo:
numera cada rodada, compara a identidade dos achados, aplica o orçamento (3 por
padrão, no máximo 6) e devolve o veredito terminal. O modelo não conta ciclos e não
declara convergência.

O comando pode alterar código, mas nunca certifica: não executa `/spec-test`, não
concede `audited`, não marca como concluída uma tarefa que nunca foi executada e
não altera o roadmap. `CONVERGED`, `PARTIAL`, `STALLED`, `INTERRUPTED` e `BLOCKED`
são resultados do comando, não estados do roadmap; `CONVERGED` não é `audited`.

Achados abertos de severidade `minor` ficam registrados como pendências visíveis
sem bloquear a convergência; achados abertos `critical` ou `major` bloqueiam.
Melhorias opcionais não são defeitos e não obrigam outra rodada. A estabilização
encerra quando não resta achado bloqueante aberto no escopo e não há problema
concreto relevante que justifique continuar — sucesso operacional nunca substitui
a certificação do `/spec-test`.

## Progressão de status

A progressão canônica é `planned → verified → in-progress → implemented → audited`.

`implemented` significa que as tarefas executadas foram registradas — não que uma
suíte de qualidade passou. `paused-resumable` é um estado operacional, não um
status do roadmap nem certificação. `audited` exige certificação vigente de um
`/spec-test` explícito e nunca é inferido de checkmarks ou de uma entrega.

## Autoridade

- Política de implementação, entrega e certificação: `sdd-contrato/sdd-base.txt` e `sdd-contrato/sdd-fluxo.md`.
- Autoridade executável dos estágios: `src/sdd/stage-contracts.ts`.
- Fluxo, responsabilidades e resultados dos comandos: `AGENTS.md`.
- Auditoria e certificação: `docs/spec-test.md`.
- Estabilização e ciclos: `docs/spec-stabilize.md`.
- Política de execução, custo e cache: `docs/execution-policy.md`.
- Relatórios de auditoria: `.dscode/reports/`.
- Ledger de estabilização: `.dscode/stabilize/`.
