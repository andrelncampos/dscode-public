# Política de execução — AI-first, cache-first e financeiramente independente

> **Autoridade canônica.** Este documento define como o DsCode decide executar
> uma chamada de LLM. Ele prevalece sobre descrições antigas de otimização
> financeira em README, `docs/configuration.md`, skills e templates. ADR-047
> registra a decisão arquitetural.

## 1. Princípio

O DsCode maximiza a capacidade técnica, a qualidade agentiva, a reutilização
efetiva de cache e a performance de cada modelo, respeitando suas capacidades e
limitações reais, **sem utilizar preços financeiros como critérios de execução**.

Preço é informação para o humano. O runtime não escolhe, limita, modifica,
degrada, interrompe nem reorganiza uma execução em função de tarifas, custos ou
orçamento monetário.

## 2. Ordem de prioridades

1. Correção e integridade da execução.
2. Qualidade da resposta e dos artefatos produzidos.
3. Aproveitamento das capacidades nativas da LLM.
4. Continuidade correta do contexto e das ferramentas.
5. Máximo reaproveitamento útil de cache.
6. Redução de latência e processamento redundante.
7. Eficiência de contexto, tokens e chamadas.
8. Resiliência e recuperação segura.

Preço não participa dessa hierarquia.

## 3. Independência financeira

### 3.1 O que o preço pode fazer

Preços, tarifas de entrada/saída/cache, custo reportado pelo provedor, custo
estimado, custo por requisição/sessão/modelo/projeto, histórico e relatórios
pertencem à camada de **observabilidade humana**. Eles continuam sendo
coletados, persistidos e exibidos (`/cost`, `/cost-plan`, `/context`,
`exit-summary`, `budget.md`).

### 3.2 O que o preço não pode fazer

É proibido usar preço para: selecionar ou substituir LLM/provider/upstream;
ordenar providers; alterar a API ou o protocolo; alterar reasoning effort;
reduzir janela de contexto, `maxTokens` ou conjunto de ferramentas; reduzir
verificações; alterar cache mode; decidir compactação; selecionar subagentes;
alterar SDD; interromper, degradar, aplicar fallback, throttling ou Batch API;
ou decidir se uma tarefa será executada.

Nenhum algoritmo operacional depende de USD, BRL, tarifas, preço por milhão de
tokens, pressão financeira, orçamento monetário ou ranking econômico.

A eleição de endpoint tem UMA autoridade: a recomendação do `/endpoint-choice`,
que é exatamente o vencedor que `/openrouter-adjust` grava. Não existe uma
segunda eleição operacional nem uma recomendação econômica paralela.

**Exceção de escopo restrito (ADR-054).** O proprietário autoriza critérios
econômicos em exatamente três pontos: a eleição do `/endpoint-choice`, o
planejamento da validação (quais candidatos o `/endpoint-measure` valida) e a
aplicação do vencedor pelo `/openrouter-adjust`. A eleição minimiza o **custo
efetivo projetado** sujeito a identidade provada, elegibilidade comprovada,
desempenho oficial válido, disponibilidade, validação funcional no protocolo
real e limites operacionais calculados sobre o universo elegível (throughput
oficial a partir de 70% da mediana, latência oficial até 150% da mediana e
disponibilidade 24h de pelo menos 99%). Não há soma ponderada de dólares,
milissegundos e tokens por segundo, e preço nunca compensa endpoint
incompatível, resposta inválida ou desempenho inadequado. Fora desses três
pontos a regra do ADR-047 permanece integral: nenhum outro caminho operacional
usa preço para selecionar, limitar, degradar, reordenar ou interromper.

A medição (`/endpoint-measure`) usa os fatos oficiais do OpenRouter como fonte
principal de desempenho e executa validação funcional limitada: os três melhores
candidatos preliminares, até três adicionais apenas quando nenhum dos primeiros
foi validado, dois probes por candidato e teto de 12 chamadas. Cada probe usa a
rota real do runtime (Responses ou Chat Completions), o identificador de modelo
efetivamente transmitido, o reasoning e as ferramentas efetivas, e
`require_parameters: true`; somente candidatos validados podem ser eleitos.
Capacidades exigidas pelo runtime (tools, reasoning, contexto dos workloads) são
requisitos de elegibilidade verificados na autoridade de economia.

O throughput efetivo local dos probes é diagnóstico e nunca substitui a métrica
oficial na eleição. A taxa de geração por janela só existe quando o stream provou
uma janela observável (pelo menos duas leituras de transporte com conteúdo); um
stream bufferizado produz `null`, nunca um número fictício.

### 3.3 Preço desconhecido

`pricingKnown = false` significa apenas **tarifa desconhecida**. Não significa
modelo indisponível, execução proibida, qualidade reduzida, cache desabilitado,
reasoning reduzido ou fallback obrigatório. A distinção `unknown != free`
permanece para a apresentação financeira, não para autorização operacional.

### 3.4 Alertas e configurações legadas

Alertas de orçamento continuam existindo como informação humana e nunca alteram
a execução. Configurações antigas (`costOptimization.*`, perfis econômicos)
continuam sendo **lidas** para compatibilidade, mas seus efeitos financeiros
sobre o runtime estão desativados. A migração é registrada em log
(`policy.migration`) e nos textos de settings. Valores do usuário não são
apagados.

## 4. Cache-first

Cache-first significa preservar o maior prefixo reutilizável possível **sem**
sacrificar correção, qualidade, privacidade ou isolamento. Não significa
maximizar a porcentagem de hit a qualquer custo.

Princípios:

- Prefixos estáveis permanecem estáveis; informação dinâmica vem depois.
- Histórico anterior é preservado; novos turnos são acrescentados (append-only).
- Ferramentas mantêm identidade, ordem e schema quando a capacidade não mudou.
- Compactação ocorre por necessidade técnica real, nunca por tarifa.
- Mudanças de modelo/provider respeitam identidade e isolamento de cache.
- Afinidade é preservada quando a rota comprovadamente a suporta.
- Cache explícito só é usado quando o provedor permite e há benefício técnico
  demonstrável; cache automático é aproveitado quando disponível.
- Nunca se altera o conteúdo semântico de uma requisição para produzir um hit.

Métricas úteis: tokens de cache read/miss, tokens de prefixo reutilizáveis,
TTFT, latência total, throughput útil, chamadas por tarefa concluída e
recuperações. Percentual de cache entre tarefas estruturalmente diferentes não
é comparável; ausência de telemetria não é zero.

Não há prewarm automático, polling para manter cache aquecido ou tráfego
artificial competindo com a execução útil.

## 5. Composição canônica do contexto

Ordem conceitual do prefixo estável, quando compatível com o protocolo:
instruções permanentes → contratos do agente → definições de ferramentas →
regras estáveis do projeto → referências compartilhadas → histórico preservado →
informação específica do turno.

Volatilidade desnecessária (timestamps, IDs de requisição, contadores,
diagnósticos transitórios) não integra o prefixo estável. Serialização é
determinística: ordem, formatação, schemas e identificadores estáveis; mensagens
já persistidas não são reescritas; conteúdo de ferramenta não é normalizado de
forma que altere a semântica.

O bloco `memory-context` respeita `memory.maxContextChars` como limite TOTAL,
incluindo a regra fixa de consulta: os turnos mais recentes são incluídos até o
orçamento, os mais antigos são elididos por contagem e o turno mais recente é
sempre representado. Quando ele sozinho excede o limite, é projetado campo a
campo — pedido, resultado e cada alteração, falha ou pendência presente mantêm ao
menos um trecho ou uma referência útil, com omissão declarada. O corte é feito em
code points Unicode, nunca em unidades UTF-16; os transcritos armazenados
permanecem integrais. A elisão é declarada, nunca silenciosa.

## 6. Estratégia por provider e modelo

A estratégia é derivada de modelo + provider + endpoint + protocolo +
capacidades declaradas + configuração do usuário + segurança. Não existe
estratégia universal rígida nem seleção por substring do nome do modelo.

- **DeepSeek direto:** Responses quando for a rota efetiva; cache automático de
  contexto; prefixos completos e histórico contínuo; nenhum parâmetro de cache
  inventado.
- **OpenRouter:** identidade de sessão/afinidade estável; `provider.order`
  explícito do usuário; fallback por disponibilidade/erro real; nenhum
  `sort: "price"`.
- **Gemini:** nativo e via agregador são rotas distintas; preservar a projeção
  de continuação existente (`runtimeContinuation`), histórico canônico, tool
  calling e reasoning metadata.
- **OpenAI:** prompt caching implícito, breakpoints suportados, histórico
  append-only, ferramentas estáveis; diferenças entre gerações respeitadas.
- **Anthropic:** o cabeçalho `anthropic-version` usa a mesma versão (`2026-10-21`)
  do corpo de Messages e da identidade de cache. `cache_control` nos blocos
  estáveis respeita os limites da API e preserva `tool_use`, `tool_result` e thinking.
  A política efetiva vem da instância (`anthropicPromptCache`: `auto`, `explicit`, `hybrid` ou `none`, com
  TTL `5m` ou `1h`, e cabeça estável de `1h` só em `hybrid` com cauda de `5m`) e
  é a mesma para chat, continuação, SDD e compactação local. No máximo quatro
  marcas; as de `1h` vêm antes das de `5m`; `cacheMode: "off"` global prevalece.
  Acerto de cache só é afirmado com `usage.cache_read_input_tokens > 0`; o
  diagnóstico nativo de cache (`diagnostics.previous_message_id`) não é emitido
  por esta versão. Preço de leitura/escrita de cache é informação, nunca critério
  para escolher estratégia, TTL, modelo, esforço ou compactação.
- **Local/vLLM:** Automatic Prefix Caching apenas quando a instância declarar;
  identidade do modelo carregado; isolamento entre sessões/projetos; nenhuma
  configuração de servidor presumida.

Quando o mecanismo de cache é desconhecido, o DsCode não afirma compatibilidade
nem inventa parâmetros.

## 7. Reasoning, contexto e compactação

Reasoning é controlado por necessidade técnica, capacidade do modelo e
configuração do usuário — nunca por preço. Não há teto universal arbitrário;
raciocínio longo não é defeito por duração; truncamento e repetição sem
progresso são diagnosticados como fatos.

Chamadas de ferramenta são contabilizadas para observabilidade — nunca como
orçamento. Nenhuma família de modelo tem teto local de quantidade de chamadas:
`UpdatePlan` e `stabilize-cycle` podem reconciliar e persistir sempre que a
invocação tiver autoridade, e uma investigação pode atravessar várias rodadas de
leitura antes de qualquer edição. Admissão e recusa pertencem às regras reais do
executor (permissões, cancelamento, escopo, falha de execução) e à detecção de
repetição efetiva (ADR-048).

Compactação é técnica. A decisão automática tem exatamente três gatilhos, nesta
precedência:

1. **pressão técnica** — a próxima requisição não cabe no orçamento seguro da
   janela efetiva, calculado por `evaluateBudget` (a mesma autoridade do budget
   guard). O limite observado do provider prevalece quando mais restritivo; a
   reserva inclui saída, reasoning, schema de ferramentas e margem de segurança;
2. **limiar explícito** do usuário (`compactionThresholdRatio`, 0,20–0,80),
   quando inferior ao limite preventivo;
3. **limite preventivo de 85%** da janela efetiva, nunca acima do orçamento
   seguro de entrada.

**Entre rodadas de ferramentas.** Um turno longo pode cruzar o limiar explícito
do usuário depois que o executor persistiu todos os resultados de um lote e
antes de a próxima requisição ser preparada. Essa fronteira consome o **mesmo
diagnóstico** do guardião por requisição: mensagens realmente reproduzidas,
schemas de ferramentas medidos, reservas efetivas de saída e reasoning, limite
observado e margem de segurança. O limiar explícito é o **mínimo** entre a razão
da instância aplicada à janela efetiva e a entrada segura desse diagnóstico. A
pressão técnica mantém a precedência: quando a requisição não cabe, a fronteira
não decide e o guardião existente compacta. O limite preventivo de 85% mantém os
seus checkpoints. A tentativa antecipada:

- exige faixa elegível e uma projeção que realmente reduza o contexto para
  abaixo do limite explícito; caso contrário, o caminho normal prossegue;
- usa a faixa efetivamente elegível DEPOIS da proteção do pedido ativo, do
  ajuste para lotes completos e do preflight de tamanho do sumarizador;
- projeta a próxima requisição com a mesma projeção de replay do guardião:
  blocos de sistema e de memória persistidos, pedido ativo com suas metas e
  expansões, cauda, pares chamada/resultado e schemas da requisição entram uma
  vez; o resumo estimado é somado. Projeção resultante ≥ limiar → nenhuma
  chamada antecipada; o motivo é registrado e o caminho normal prossegue;
- preserva a solicitação humana ativa (conteúdo, ID, papel, expansão e metadados
  SDD) e nunca a compacta; se a faixa colidir com ela, seleciona o lado elegível
  maior e mantém os resultados mais recentes;
- preserva IDs, ordem das chamadas/resultados, marcadores e evidências duráveis,
  e nunca divide um lote de ferramentas;
- ocorre no máximo uma vez por candidato (revisão do histórico + faixa
  elegível); um novo lote é um novo candidato;
- é serializada com todas as demais compactações da sessão; o diagnóstico é
  recalculado sobre a revisão de histórico que a decisão serializada persiste;
- funciona com cache ligado e desligado usando a mesma projeção (o ramo sem
  cache recebe a projeção da requisição, nunca uma base zero);
- relê o histórico compactado e reprojeta a requisição e o diagnóstico antes do
  envio; antes e depois medem os mesmos componentes; o cache epoch segue a
  derivação existente.

Sem razão explícita, essa fronteira não faz nada. Ela nunca usa preço, taxa de
acerto de cache ou contagem de mensagens.

A pressão técnica é calculada sobre a **requisição preparada**, não sobre o
contador `activeTokens` persistido — que continua apenas como diagnóstico. O
guardião projeta as mensagens efetivamente reproduzidas:

- expansão persistida + `sddContextPack` + `sddStageFeedback`, somados uma única
  vez; o comando curto não substitui a expansão;
- resultados de ferramentas **apenas quando pareados** com a chamada
  correspondente pela mesma autoridade do conversor; resultados órfãos não
  consomem orçamento;
- compactadas e `nonReplayable` excluídas;
- comandos legados com corpo renderizado dinamicamente declarados como
  `unmeasuredRenderMessages`: a parte conhecida é contada e a incerteza do
  template é registrada, nunca fingida. Comandos novos (`/init`, `/quickstart`,
  `/spec-plan`, `/spec-status`, `/spec-stabilize` e SDD interativo) são
  materializados UMA vez na criação da mensagem, com os mesmos renderizadores do
  conversor; o texto persistido é o que fundamenta orçamento, payload e
  histórico.

O tamanho real dos schemas de ferramentas, a reserva de saída efetiva e a reserva
de reasoning declarada entram na mesma conta. O piso fixo de 2.000 tokens para
ferramentas só é usado quando o conjunto real não pode ser medido; nunca é somado
duas vezes. O `agentOutputBudget` e a fração de 50% são a **política padrão**;
quando há `maxTokens` explícito, a reserva representa a saída efetivamente
permitida até o `maxOutput` real. Se entrada + saída solicitada não couber, o
guardião reporta pressão real e não reduz silenciosamente a saída. O checkpoint
continua antecipado; antes do I/O o guardião reavalia e compacta uma única vez
pelo caminho existente.

Conteúdo multimodal é declarado, não inventado: partes de texto em
`contentParams` são contadas; imagens e outras partes não textuais entram como
**consumo não quantificado** (`multimodal-partial`), nunca como zero. O DsCode
não converte bytes em tokens por proporção universal, não chama o provedor para
medir e não bloqueia uma requisição válida só porque o custo multimodal é
desconhecido; a margem de segurança existente permanece. Avisos de excesso de
orçamento são diagnóstico humano (log e superfície transitória) e nunca entram
no histórico enviado à LLM.

Os gatilhos antecipados de 60% (remoto) e 75% (local) foram aposentados. Nenhum
preço, tarifa de cache, custo de reprocessamento, acerto de cache ou ausência de
telemetria participa. O relatório financeiro da compactação é observação e nunca
altera a decisão.

A compactação por pressão técnica é obrigatória e não é adiada por cache. O
contexto é preservado enquanto tecnicamente seguro, independentemente de o
provedor ter reportado acerto de cache. A prova de continuidade e o `cacheEpoch`
continuam como diagnóstico de regressão de cache — não são gatilho nem veto de
compactação.

A prova de continuidade é própria e não se confunde com contagem:

- o prefixo ativo anterior continua byte-idêntico no início do histórico atual —
  um fingerprint do histórico, não o `cacheEpoch`;
- mesmo modelo, provider, endpoint e protocolo **observado** (desconhecido nunca
  conta como igual);
- hash do prefixo canônico (system/agent-contract/tools) inalterado;
- nenhuma compactação reconhecida desde a medição.

`cacheEpoch` é um contador de resumos de compactação, não prova de imutabilidade.
Contagem de mensagens ou de tokens também não é identidade.

Duas bases de token nunca são comparadas: os tokens de prompt que o provedor
contabiliza (hit+miss, incluindo instruções e ferramentas) e a estimativa local
do histórico. O cache read reportado é retrospectivo, fica no relatório e não
vira promessa de reuso futuro. O checkpoint usa a MESMA política da decisão
interna — inclusive quando `compactSession()` é chamado sem `modelRuntime`.
Uma compactação forçada que a política automática não pediu é registrada como
`manual-force`.

## 8. Seleção de modelos e roteamento

A seleção automática considera capacidade técnica, compatibilidade com
ferramentas, qualidade demonstrada, janela, latência observada, throughput,
estabilidade, disponibilidade, confiabilidade do protocolo, reutilização de
cache e configuração explícita do usuário. Nunca preço.

Perfis legados:

- `lowest-price` (OpenRouter): nome mantido para leitura; resolve para o mesmo
  conjunto técnico de `reliable-economy`. `sort: "price"` não é enviado. A UI
  informa que o perfil é legado e pede uma escolha técnica.

- `reliable-economy` (default): disponibilidade e confiabilidade técnica; sem
  critério de preço.
- Perfis SDD (`economic`, `balanced`, `quality`, `single`): tabelas estáticas de
  rotas por etapa. São escolhas explícitas do usuário e não consultam preços. O
  nome `economic` é histórico; sua rota é DeepSeek V4 Pro em todas as etapas.

Seleções explícitas de modelo/provider do usuário são preservadas.

`max_price` permanece legível em configurações antigas e **nunca** é enviado ao
OpenRouter em nenhuma rota ou perfil; `sort: "price"` (string ou objeto) é
removido pela mesma autoridade que constrói a política. Preferências técnicas —
`order`, `only`, `ignore`, fallbacks, `require_parameters`, quantizações,
`data_collection`, `zdr`, throughput e latência preferidos — são preservadas.

## 9. SDD

A mudança de política não altera a semântica do SDD: `/spec-plan`, `/spec-pipe`
(Delivery-First até `implemented`), `/spec-test` (diagnóstico independente),
`/spec-stabilize`, NONSTOP, KISS, contratos congelados, autoridades de
certificação e execução permanecem. Nenhum gate financeiro existe ou será
criado. O SDD não reduz qualidade, contexto, reasoning, ferramentas ou
verificações por preço.

## 10. Settings, UI e migração

Settings e UI refletem a prioridade técnica: cache mode, protocolo, reasoning,
limites técnicos, compactação, estratégia de provider e modelo efetivo.
Informações financeiras aparecem como informação, não como comandos.

Configurações antigas continuam reconhecidas. `costOptimization.mode = "active"`
é observacional; a migração é avisada uma vez por processo. `openaiBatch` é
explícito e nunca selecionado automaticamente por economia.

A contabilidade financeira é observação: uma única leitura do ledger por
requisição, sem duplicar agregações, e uma falha da camada financeira nunca
interrompe a execução. Batch é capacidade **técnica**: autorizado pelo próprio
`openaiBatch.enabled` e pela elegibilidade do descriptor/provider, sem exigir
`costOptimization.mode = "active"`.

## 11. Observabilidade e segurança

A telemetria distingue dados observados, estimados e desconhecidos. Ela nunca
registra prompts completos, arquivos privados, resultados sensíveis, API keys,
credenciais, reasoning privado, thought signatures ou conteúdo externo; usa
digests e medidas estruturais. O diagnóstico causal preserva as correções de
fingerprint, rota e compactação: crescimento legítimo não é reescrita, mudança
dinâmica não é payload idêntico, rota desconhecida permanece desconhecida e
nenhuma causa é inventada.

## 12. Aceitação e verificação

A política é verificável por testes determinísticos, sem chamadas pagas:

- independência financeira (tarifa alterada não muda plano/payload);
- preço desconhecido não altera a execução;
- configuração econômica legada não roteia por preço;
- prefixo estável em múltiplos turnos (append-only);
- ferramentas estáveis e mudança legítima detectada;
- compactação técnica (limiar, sem veto financeiro);
- perfis OpenRouter sem `sort: "price"`;
- diagnósticos de cache sem causa inventada;
- SDD e governança inalterados.

Não se declara ganho de cache ou de custo sem medição real. Não se promete hit
garantido de nenhum provider. O comportamento do upstream permanece fora do
controle do DsCode.
