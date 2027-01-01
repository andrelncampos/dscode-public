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
aplicação do vencedor pelo `/openrouter-adjust`. A eleição maximiza a
**pontuação de custo-benefício** (média geométrica ponderada com referências
fixas de 0,01 USD por milhão de tokens de entrada, 100 tok/s e 1 s; só o perfil
nomeado de pesos varia: `balanced` — padrão — custo 60%, velocidade 35%,
latência 5%; `power` custo 35%, velocidade 55%, latência 10%; `economic` custo
80%, velocidade 19%, latência 1%) sujeita a identidade provada, elegibilidade
comprovada, desempenho oficial válido, disponibilidade, validação funcional no
protocolo real e limites operacionais calculados sobre o universo elegível
(throughput oficial a partir de 70% da mediana e disponibilidade 24h de pelo
menos 99%; a latência oficial não é eliminatória, apenas ponderada pelo perfil
ativo e usada nos desempates). A pontuação nunca compensa endpoint incompatível, resposta
inválida ou desempenho inadequado, e não se aplica fora desses três pontos. Fora deles a regra do ADR-047 permanece
integral: nenhum outro caminho operacional usa preço para selecionar, limitar,
degradar, reordenar ou interromper.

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

Compactação é técnica. A decisão usa uma única autoridade de medição por
sessão, revisão e rota: $L$ é a janela total efetiva (limite observado do
provider prevalece quando mais restritivo); $I$ é o teto seguro de entrada
(`allowedInputTokens`, mínimo entre o limite real de entrada, quando declarado,
e $L$ menos as reservas efetivas de saída, reasoning conforme o protocolo,
schemas de ferramentas medidas e margem de segurança); o limiar é
$T = \min(\lfloor 0{,}85L \rfloor, 250\,000, I)$ sem razão explícita e
$T = \min(\lfloor 0{,}85L \rfloor, \text{razão explícita} \times L, I)$ com ela; o
alvo pós-compactação é $A = \min(\lfloor 0{,}8T \rfloor, I)$, ou 150 000 quando
o teto de 250 000 é o limite que valeu (limitado ao piso
irredutível comprovado). Os três gatilhos automáticos continuam nesta
precedência:

1. **pressão técnica** — a requisição preparada não cabe em $I$;
2. **limiar explícito** do usuário (`compactionThresholdRatio`, 0,20–0,80);
3. **limite preventivo**: 85% da janela efetiva ou 250 000 tokens, o que for
   menor, nunca acima de $I$. A razão explícita substitui o teto de 250 000.

Uma redução parcial útil é progresso sob **qualquer** razão, inclusive a
explícita: após cada commit a projeção é refeita e a coordenação continua
enquanto a entrada estimada estiver em $T$ ou acima e existirem unidades
elegíveis, até o alvo $A$ ou até um limite derivado do volume a reduzir. Não há
contagem fixa de tentativas; a mesma revisão/rota/recorte não é repetida e,
abaixo de $T$, o prefixo não é reescrito. O teto da episódio é derivado do
volume, da capacidade real do compactador e fica limitado por uma trava de
segurança documentada. Razão explícita não veta redução parcial; preço, taxa de
cache, contagem de mensagens ou de chamadas de ferramenta nunca decidem
compactação.

**Resultados antigos antes do resumo.** Ao atingir $T$, a sessão primeiro troca
resultados antigos de ferramentas de leitura (arquivos, buscas e páginas web) por
uma referência curta, todos no mesmo commit. O último lote nunca entra, porque o
modelo ainda não o viu. Se só isso alcançar $A$, não há chamada de resumo; se não
alcançar, nada é trocado e o resumo normal segue sobre o histórico íntegro. O
conteúdo original continua no registro da sessão (ADR-064).

**Planejamento por unidades.** O planejador mede unidades indivisíveis de
replay com a mesma projeção do guardião: pedido humano ativo, instruções
protegidas, marcadores estruturais, lotes completos `assistant + tool results`
(pareados pela autoridade do conversor), respostas, resumos e mensagens não
reproduzíveis. Ferramenta isolada nunca é estimada como se a chamada não
existisse; o requisito mínimo de cinco mensagens não existe — uma única mensagem
antiga grande já é candidata. Resumos ativos participam da consolidação e são
excluídos do replay no mesmo commit; histórico antes de um resumo não fica
eternamente inelegível. O planejador prioriza a maior redução útil, preserva a
cauda de trabalho recente enquanto o resultado permanece abaixo do teto técnico
e só a inclui quando ela própria ocupa a janela. Nunca compacta o pedido humano
ativo, lote pendente, autorização em aberto, stream parcial ou mensagem
incompleta/não reproduzível.

**Capacidade efetiva e compactação progressiva.** O modelo de compactação vem da
operação `compaction` autorizada na matriz e de suas capacidades hidratadas; a
ausência/revogação da rota mantém os originais e não autoriza usar o owner por
improviso. Cada chamada ao sumarizador recebe explicitamente o teto de saída
(`maxTokens`) e um orçamento de entrada derivado da janela real do
compactador; o limite de 40% é orçamento por chamada, não veto ao recorte. Se a
história selecionada não cabe em uma chamada, sua representação é dividida em
fragmentos com referência ao original, sumarizada e agregada hierarquicamente;
lotes continuam atômicos no replay, só a representação é fatiada. Rejeição de
contexto do próprio compactador reduz o recorte e tenta de novo; o commit só
ocorre depois de representação completa e validada. O prompt do sumarizador
inclui o texto materializado das expansões, segmentos SDD, IDs originais,
efeitos confirmados, erros pendentes e orçamento de saída; nunca inclui
credenciais, reasoning privado, assinaturas ou blocos opacos de continuação.

**Resumo, validação e transação.** O resumo só é aceito com término provado,
conteúdo não vazio e redução efetiva positiva calculada com o resumo REAL pela
mesma projeção do owner; resumo vazio, truncado, inválido, igual ou maior que o
trecho não autoriza descarte. A transação do `SessionStore` verifica IDs,
ordem, digests do trecho e dos fatos protegidos, digest da história completa e
contagem de linhas, insere/substitui o resumo e marca os originais e resumos
consolidados no mesmo commit; cancelamento ou divergência preservam o histórico
anterior intacto. O mesmo commit invalida, sem apagar, envelopes de continuação
(OpenAI/Responses, DeepSeek/Meta e Anthropic) de turnos retidos, para que a
cadeia antiga não reintroduza a história arquivada. Resultados distinguem
abaixo-do-limiar, redução-parcial, alvo-atingido, piso-irredutível,
sem-candidato, falha-compactor, divergência e cancelamento.

**Recuperação de saturação.** Rejeição de contexto confirmada por código/campo
estruturado do provider, limite total/entrada declarado ou razão de término
específica (`model_context_window_exceeded` e equivalentes) é classificada
fora de `max_tokens`, quota, schema, rate limit ou autenticação. Antes do retry
genérico, a sessão compacta na MESMA rota e reenvia uma requisição
demonstravelmente menor, sem reexecutar ferramentas. Limites aprendidos são
escopados por modelo/instância/provider/protocolo/endpoint (sem segredo) e não
contaminam outras rotas; quando o provider não informa número, a rejeição prova
que a projeção falhou e uma calibração conservadora limitada por sessão+rota
reduz a próxima tentativa sem fabricar limite observado. Requisição que não
cabe nunca é enviada; um piso irredutível (pedido ativo, instruções e schemas
maiores que $I$) para de forma recuperável, preserva o trabalho e informa como
reduzir a entrada ou configurar o compactador — nunca recomenda `/clear` como
tratamento normal. Compactação nativa suportada pelo protocolo continua sendo
usada apenas com prova de redução efetiva e nunca é transmitida a outro
provider; o histórico local compactado não é reenviado por cadeia opaca.

**UX e observabilidade.** Uma única fotografia por sessão/revisão/rota alimenta
TUI e `/context`: janela efetiva, entrada efetiva estimada ou medida, percentual
sem clamp, teto seguro, reservas, margem, limiar, alvo, cobertura, antes/depois
e estado da última compactação. A TUI mostra uma linha simples (com `~` quando
é projeção local) e sinaliza ação quando necessária; o detalhe fica em
`/context`. Ao iniciar, há feedback discreto "Compactando contexto para
continuar…"; ao concluir, uma indicação de redução e continuação automática. Os
logs estruturam sessão/execução/requisição, propósito, limites/proveniência,
seleção, fragmento/recorte, capacidade do compactador, antes/depois, progresso,
resultado e classificação de erro, sem prompts nem segredos.

**Limitações declaradas.** A projeção local é rápida (0,3 token/caractere não CJK, 0,6 CJK) e registra
como fatos diagnósticos as partes multimodais não textuais e os renders legados
não medidos, sem converter bytes em tokens por proporção arbitrária; ela não é
uma garantia de tokenização exata de todo provider. Limites observados e calibração são por
rota; mudar rota/configuração invalida o fato antigo. Provider sem API de
contagem autorizada não é chamado apenas para medir; usage real da mesma rota
serve como calibração diagnóstica, jamais como margem reduzida por uma amostra.
Homologação em provider real com sessão longa e compactação efetiva é um passo
separado e deve ser registrada como tal quando não executada.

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
