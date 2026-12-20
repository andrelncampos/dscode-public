# `/spec-stabilize` — revisão e correção de uma implementação entregue

> **Documento canônico do comando.** O contrato operacional do SDD vive em
> `sdd-contrato/` (no checkout do projeto). Este documento descreve o comando e não
> substitui o contrato.

## 1. Para que serve

O fluxo SDD entrega e certifica:

```
/spec-pipe  →  implemented  →  /spec-test  →  audited
```

Faltava o passo de **engenharia** entre os dois: revisar o que foi entregue,
encontrar defeitos reais, corrigi-los e reavaliar. `/spec-stabilize` é esse passo.

| Comando | Responsabilidade |
|---|---|
| `/spec-pipe` | **constrói** o que a especificação pede |
| `/spec-stabilize` | **melhora e estabiliza** o que já foi entregue |
| `/spec-test` | **audita e certifica** a conformidade |

Cada um tem uma única responsabilidade. Nenhum substitui o outro.

## 2. Quando usar

Use quando a implementação já existe e você quer que ela seja revisada e
corrigida — depois de um `/spec-pipe`, depois de trabalho feito diretamente no
código, ou antes de pedir uma auditoria. Não é necessário que a implementação
tenha sido produzida pelo SDD: a fonte de verdade é a combinação entre contratos
aplicáveis, documentação canônica e comportamento efetivo do código.

O comando é **opcional**. Ele nunca é executado automaticamente pelo
`/spec-pipe` e não é uma etapa obrigatória do fluxo.

Specs ainda não totalmente entregues (`verified`, `in-progress`) podem ser
estabilizadas: o prompt informa explicitamente que a implementação é parcial e
que trabalho nunca implementado é uma lacuna a relatar — não uma regressão.

## 3. Como selecionar

```text
/spec-stabilize 4040                 # uma spec
/spec-stabilize 4010,4020,4030       # várias
/spec-stabilize 4010, 4020, 4030     # espaços após as vírgulas são aceitos
/spec-stabilize 1..16C               # intervalo
/spec-stabilize --cycles 5 4040      # orçamento explícito (1..6)
```

O intervalo é interpretado pela **ordem canônica do roadmap**: vai da linha do
primeiro identificador até a linha do segundo, inclusive, como aparecem em
`management/roadmap.md` — nunca por comparação lexicográfica de texto. Um
identificador inexistente, um intervalo invertido, um orçamento fora da faixa ou
uma spec sem implementação (`planned`, `proposed`, `discarded`) produzem um
diagnóstico e **nada é executado**.

Zeros à esquerda são normalizados para a identidade canônica do roadmap
(`04040` → `4040`).

## 4. Como funcionam os ciclos

Cada ciclo tem três atividades:

1. **Encontrar** — identificar o escopo, ler os achados já persistidos, ler só os
   documentos necessários, localizar o código que realmente implementa e seguir os
   caminhos de execução e os consumidores diretamente afetados. Sem revisão
   exaustiva do projeto; o escopo só cresce diante de evidência concreta.
2. **Resolver** — para cada problema relevante: confirmar, achar a causa raiz,
   corrigir a causa raiz e verificar com a menor checagem suficiente. Se a
   investigação mostrar que o problema não existe, encerrá-lo como `refuted`; se
   for uma lacuna de verificação que agora pode ser verificada, encerrá-la como
   `verified`. Nenhum dos dois exige mudar código.
3. **Registrar e concluir** — registrar o ciclo (lista completa, mesmas `key`,
   `verifications` com o que foi efetivamente rodado ou inspecionado) e ler a
   resposta do runtime: próximo ciclo ou resultado terminal.

**O ciclo é controlado pelo runtime, não pelo modelo.** A ferramenta
`stabilize-cycle` abre a execução (`action="begin"`), numera e registra cada
rodada (`action="record"`) e devolve ou o próximo ciclo, ou o resultado terminal.
O modelo não conta ciclos, não decide progresso e não declara convergência: ele
relata a lista **completa** de achados com a mesma `key` a cada rodada, e o
runtime compara identidades para saber o que abriu, o que fechou e o que
permaneceu aberto. O registro fica em `.dscode/stabilize/`.

**Isolamento de contexto.** A invocação roda em sessão técnica dedicada, sem a
memória conversacional e sem o histórico da sessão principal. É o mesmo mecanismo
de isolamento das etapas técnicas do SDD: o comando não precisa da conversa e
cada ciclo não deve reenviá-la. A continuidade entre invocações vem do ledger
persistido e das evidências que ele guarda — nunca da reprodução do chat.

## 5. Como a convergência é determinada

A convergência é um veredito **do runtime** (`CONVERGED`), não uma afirmação do
modelo. O runtime a concede quando a rodada:

1. não deixa achado bloqueante aberto (achados `minor` abertos permanecem como
   pendências registradas) e não reabre nada já resolvido;
2. não produz fechamento sem prova (correção `fixed` sem mudança observada);
3. registra uma **investigação que o runtime consegue observar** — um achado (cujo
   fechamento já é governado por evidência) ou uma atividade que a sessão
   realmente executou.

A atividade observada vem dos registros duráveis da própria sessão: uma ferramenta
de inspeção (`read`, `grep`, `inspect`…) ou um comando/validação realmente
executado, ou evidência persistida revalidada contra os bytes atuais (prova de um
ciclo anterior ainda válida, ou intake de auditoria revalidado no `begin`). Uma
frase em `verifications` não é observação: relatório vazio + frase arbitrária não
converte.

Não existe exigência incondicional de segunda passada. O orçamento é um **teto**,
nunca um mínimo: uma rodada honesta que nada encontrou converge no primeiro ciclo,
e uma correção provada no mesmo ciclo em que foi descoberta também. A única coisa
que o runtime recusa é a lista vazia sem trabalho correspondente — ela não é
evidência de estabilidade.

Duas regras tornam isso verificável em vez de retórico:

- **Achado omitido continua aberto.** A comparação é feita sobre o estado
  consolidado (o que o registro já sabia + o que a rodada relatou), nunca sobre o
  relatório isolado. Deixar de citar um achado não é corrigi-lo.
- **Esquecer não fecha nada.** Um achado só sai de `open` por transição explícita
  (`fixed`, `refuted` ou `verified`), e todas exigem evidência.

O veredito é governado pela **prova vigente**: uma correção `fixed` sem prova
válida — ou cuja prova foi invalidada — não conta como fechada, e uma leitura
inconclusiva de caminho citado impede confirmar a estabilidade. O motivo terminal
nomeia cada condição separadamente (correção sem prova, leitura inconclusiva,
prova invalidada) em vez de resumi-las como "não convergiu".

Antes de registrar um ciclo, o modelo deve garantir, no escopo selecionado:

1. nenhum defeito crítico ou grave (P0/P1) em aberto;
2. as correções aplicadas verificadas e nenhuma regressão relacionada conhecida;
3. pendências `minor` (P2) registradas e visíveis;
4. hipóteses ou lacunas de verificação materiais investigadas ou relatadas como limitações;
5. obrigações documentais e arquiteturais aplicáveis consideradas.

A afirmação honesta é: **"não foram encontrados defeitos relevantes
remanescentes no escopo verificado, segundo as verificações executadas"**. Isso
não é ausência absoluta de defeitos.

### Suficiência operacional, severidade e encerramento

A severidade dos achados segue a escala universal do `AGENTS.md` ("Operational
sufficiency, evidence and closure"): **P0/crítico** (segurança, integridade ou
continuidade operacional), **P1/grave** (defeito funcional relevante),
**P2/moderado** (defeito concreto de impacto limitado, que pode ficar registrado
como pendência) e **P3/melhoria opcional** (não é defeito e **não** é registrado
como achado). No ledger, `severity` usa `critical|major|minor` para P0|P1|P2. A
severidade decorre do impacto real, não da localização no código, e exige
evidência concreta; hipóteses não são defeitos e não provocam alteração de código
por si mesmas.

Um achado aberto `critical` ou `major` bloqueia a convergência. Um achado aberto
`minor` permanece visível no ledger e no relatório terminal como pendência
registrada e **não** bloqueia a convergência. `preexisting-unrelated` continua
informativo. Um ciclo honesto que não encontrou defeito relevante novo no escopo
é um resultado válido: não há obrigação de encontrar ou corrigir algo, e melhorias
opcionais não provocam nova rodada.

A estabilização pode ser encerrada quando não resta achado bloqueante aberto no
escopo, as verificações proporcionais foram registradas e não há problema
concreto relevante que justifique continuar modificando o código. Suficiência
operacional é uma recomendação de engenharia — não é estado do SDD, não substitui
a certificação, não concede `audited` e não cria gate. O `/spec-test` mantém o
rigor próprio: requisito explícito não atendido ou não comprovado continua
impedindo `audited`, qualquer que seja a severidade operacional.

### 5.1 O que o runtime exige de cada achado

| Campo | Regra |
|---|---|
| `key` | identidade estável; **duplicata é recusada** |
| `classification` | `confirmed-defect`, `probable-defect`, `verification-gap`, `preexisting-unrelated` ou `hypothesis` |
| `severity` | `critical`/`major`/`minor` = P0/P1/P2; aberto `minor` é pendência registrada e não bloqueia a convergência |
| `status` | `open`, `fixed`, `refuted` ou `verified` |
| `evidence` | **obrigatório** em `fixed`, `refuted` e `verified` (mínimo 12 caracteres) |

Um ciclo que fecha algum achado precisa relatar também `verifications` — o que foi
efetivamente executado e o resultado. Sem isso o registro é recusado, e a
alternativa honesta é manter o achado aberto.

A classificação e a severidade **não são decorativas**: `preexisting-unrelated`
continua visível em todos os relatórios sem bloquear a convergência, e achados
abertos de severidade `minor` permanecem visíveis como pendências registradas sem
bloquear. Um achado aberto `critical` ou `major` bloqueia a convergência do escopo
selecionado.

Uma vez que o ledger já conhece o achado, a classificação faz parte do que a
investigação estabeleceu: **mudá-la exige evidência própria** (o texto da linha
anterior não sustenta a revisão), e `verified` só encerra `verification-gap`. Um
`confirmed-defect` não vira `preexisting-unrelated` nem `hypothesis` por
relabelling, e uma linha inválida nunca apaga o achado anterior — a classificação
anterior permanece e continua bloqueando. A recusa é informada no retorno do
`record`.

O runtime **não** reexecuta o trabalho para conferir a evidência. Ele garante que
uma correção não possa ser declarada sem nada verificável; a verificação em si é
responsabilidade de quem executa — e a certificação continua sendo do
`/spec-test`.

### 5.2 Prova persistida por achado (`proofs`)

Toda correção observada gera uma linha no campo `proofs` do ledger
`.dscode/stabilize/<seleção>.json`:

| Campo | Significado |
|---|---|
| `findingKey` | achado a que a prova pertence |
| `path` | caminho canônico, relativo à raiz real, com `/` e sem `./` |
| `hash` | sha256 dos bytes finais observados |
| `cycle` | ciclo que observou esses bytes |
| `mutationObserved` | a mutação foi observada **e** atribuída a esta invocação |
| `staticVerification` | `satisfied`, `unsatisfied` ou `unknown` |
| `history` | `valid` ou `invalidated` |
| `invalidatedReason` | motivo da invalidação, quando houver |

A prova carrega **quatro fatos independentes** e nunca infere um do outro:
identidade de bytes (`hash`), mutação observada (`mutationObserved`), verificação
estática da obrigação declarada (`staticVerification`) e validade histórica
(`history`). Bytes iguais provam identidade — nunca autoria.

Uma correção só conta como provada quando existe uma prova com `history: valid`
cujo `path` pertence aos arquivos que o **próprio achado declara**. Um achado sem
arquivo declarado não tem vínculo a verificar: a correção permanece não provada,
por mais que o projeto tenha mudado.

**Revalidação sem escrita.** Ao retomar, o runtime relê o disco e compara o hash:
nenhum arquivo é escrito e nenhum subprocesso de validação é executado. Hash igual
mantém a prova intacta; caminho ilegível permanece inconclusivo — nunca vira
refutação por omissão; divergência só é creditada quando esta invocação observou a
mutação, e nesse caso a prova é estendida aos bytes finais. Divergência não
observada invalida a prova (`external-change`), assim como caminho ausente
(`artifact-absent`) e caminho fora da raiz (`path-outside-root`). Invalidação
histórica é durável: reler os mesmos bytes antigos não reativa a prova.

**Ausência é uma observação própria.** `missingFiles` registra os caminhos citados
enquanto ausentes. Um caminho que reaparece depois é uma **criação** — progresso
real, mesmo que os bytes coincidam com o fingerprint anterior. Continuar ausente
não é uma nova remoção: já foi contado uma vez. Fingerprint legado sem `hash`
segue as mesmas duas regras; a ausência persistida decide, nunca o fallback de
tamanho/data.

## 6. Limites, configuração, cancelamento e retomada

- Orçamento padrão de **3 ciclos**; o máximo é **6**. O runtime recusa um ciclo
  além do orçamento.
- Configure com `--cycles N` (1..6). O valor é validado antes de qualquer
  mutação, chega ao registro persistido e nenhuma configuração excede 6.
- **O orçamento pertence à invocação, não à execução.** Uma retomada após
  `PARTIAL` abre um orçamento novo sobre o mesmo histórico — o registro acumulado
  é preservado, e o ciclo não é recusado como "4/3".
- Convergência encerra antes do limite.
- **Progresso é observado, nunca declarado:** achado novo, correção fechada,
  regressão reaberta — ou **mudança real de conteúdo** em um arquivo citado (hash
  diferente do registrado). O registro de mutações guarda a transição observada
  contra o conteúdo ANTERIOR do arquivo: reescrever o mesmo conteúdo é uma
  tentativa, não uma mudança, e não é registrada. Reescrever a lista de arquivos
  ou enviar uma lista de verificações mais longa não muda nada: o runtime não
  trata texto como trabalho.
- **Estagnação**: uma rodada que nada abre, nada fecha, nada reabre e não relata
  trabalho novo enquanto há achados abertos encerra como `STALLED` — não se repete
  uma tentativa que não pode progredir.
- **Posse e retomada.** O registro grava o dono da execução (sessão, **invocação**
  e um registro de vivência com PID e heartbeat). Uma execução `active` pertence a
  quem a abriu: outra invocação é recusada. `takeover: true` **não** é prova
  suficiente, e uma invocação DIFERENTE também não é: identidades distintas apenas
  mostram que as invocações são diferentes, e duas podem coexistir no mesmo
  processo. A recuperação só é autorizada quando a autoridade de vivência dos
  locks de execução classifica o dono como `DEAD` (PID inexistente ou prova de
  boot); dono vivo ou ambíguo mantém o ledger, e um registro sem dono nunca é
  presumido morto — ausência de evidência não é prova de morte. O caso ambíguo
  (processo vivo, invocação encerrada) é resolvido pela **interrupção durável do
  runtime**, que grava o estado terminal sob o mesmo lock, e não por apropriação.
  A troca de propriedade fica escrita no ledger.
- **Encerrar não exige alterar código.** Registrar o ciclo é sempre admitido: não
  existe teto local de chamadas de ferramenta (ADR-048), e um run não pode ficar
  sem desfecho porque o único ato capaz de encerrá-lo estava bloqueado. A ausência
  de escrita durante a investigação é um estado válido.
- **A finalização é do runtime.** Se o turno termina em veto terminal (estagnação)
  com um ledger `active` da própria invocação, o runtime persiste
  `interrupted` com o motivo, sem exigir mais uma chamada de ferramenta do modelo.
  A checagem de posse do ledger recusa encerrar execução de outra invocação.
- **Cancelamento (Esc) atinge a sessão técnica.** O `/spec-stabilize` roda numa
  sessão isolada, então o cancelamento da interface é direcionado a ela — nunca à
  conversa, que mantém o ponteiro, o transcript e o status intactos. A mesma regra
  vale quando a execução está parada aguardando permissão: o cancelamento encerra a
  sessão técnica e devolve o ponteiro à conversa. Aprovar ou negar a permissão
  também termina com o ponteiro de volta na conversa.
- **Cancelar preserva e torna retomável.** O ledger da invocação cancelada é
  encerrado como `interrupted` com o motivo, pela mesma autoridade de finalização
  (mesmo lock, mesma checagem de posse) — as correções já registradas permanecem e
  uma invocação seguinte retoma o run. Um veredito que o modelo já registrou nunca é
  sobrescrito.
- **Orçamento esgotado** com achados abertos encerra como `PARTIAL`; preserve
  todas as correções válidas.
- **Retomada**: uma nova invocação com a mesma seleção continua o registro
  persistido. A identidade dos arquivos acompanhados é o **hash do conteúdo**
  (não tamanho nem data), o conjunto de arquivos é **acumulado** entre ciclos e um
  caminho que resolva para fora do projeto (symlink) nunca é acompanhado. Se o
  trabalho externo alterou um arquivo monitorado, o runtime **descarta** os
  achados obsoletos e diz por quê — a investigação recomeça, e isso é reportado
  como invalidação, nunca como retomada integral.
- **Duas sessões** não podem gravar o mesmo registro ao mesmo tempo: as ações que
  mutam o ledger correm sob o lock durável do projeto, e a segunda recebe uma
  recusa explícita em vez de sobrescrever o trabalho da primeira.
- **Registro corrompido** falha fechado: o comando recusa em vez de inventar uma
  execução nova.
- **Continuidade:** um ledger `active` é trabalho inacabado, não um veredito. Se o
  modelo tentar concluir a resposta com o ledger aberto, a sessão veta a conclusão
  pelo **mesmo mecanismo** que já veta um plano pendente: injeta a instrução de
  voltar ao `stabilize-cycle` (`record` ou `interrupt`) e continua o turno. O veto
  compartilha o limite de tentativas de estagnação, então não vira laço infinito —
  ele falha honestamente. `converged`, `stalled`, `partial`, `interrupted` e
  `blocked` **não** vetam nada: nesses estados a invocação terminou de verdade.
- **Isolamento:** o ledger pertence à sessão que o abriu (`sessionId`). O veto só
  considera uma execução **daquela** sessão — uma estabilização ativa nunca
  bloqueia uma conversa comum, outro comando, outra sessão do mesmo projeto ou uma
  execução isolada de SDD. Ledger sem dono registrado não veta nada (continua
  retomável por `begin`).
- **Limite remanescente:** o veto mantém a invocação viva; ele não reabre uma
  sessão já encerrada nem dispara trabalho depois de um cancelamento. Retomar a
  partir de uma sessão nova continua sendo ação do usuário.
- A validação é proporcional: inspeção estática e testes direcionados durante os
  ciclos; validação mais ampla só quando o impacto justifica.

## 7. Resultados

`CONVERGED`, `PARTIAL`, `STALLED`, `INTERRUPTED`, `BLOCKED` são resultados **do
comando**, produzidos pelo runtime, não estados do roadmap. Nenhum deles altera o
status da spec, e `CONVERGED` não é `audited`.

O relatório final é gerado a partir do que o runtime observou: specs analisadas,
ciclos realmente executados, achados por status, rastreabilidade por spec,
arquivos declarados, verificações relatadas e o motivo do encerramento.

## 8. Por que não equivale a certificação

Estabilizar **não** é certificar:

- `/spec-stabilize` não concede `audited` e não infere conformidade.
- Ele não executa `/spec-test` e não fabrica evidência certificadora.
- Ele não altera contratos congelados para ajustar o requisito ao código, nem
  relatórios históricos de auditoria.
- Ele não marca tarefa concluída que nunca foi executada.

A autoridade de certificação permanece exclusivamente no `/spec-test`, que roda
somente quando o usuário pede. Depois de estabilizar, rode:

```text
/spec-test 4040
```

A auditoria verifica a conformidade sem confiar na avaliação do estabilizador.

## 9. Custo de leitura do ledger

O `begin` devolve um `runId`; o tool o vincula à invocação que o runtime forneceu
(raiz do projeto, sessão e invocação). Ao encerrar o turno, a reconciliação lê
**um** ledger — o vinculado — e valida dono e schema antes de decidir. Uma
invocação que nunca chamou o tool não faz nenhuma leitura nem listagem do store,
mesmo com centenas de ledgers de outras execuções. A retomada legada sem vínculo
continua permitida: é o único caso que faz uma busca para recuperar a entrada, e o
vínculo é liberado quando o veredito terminal é reconhecido.
