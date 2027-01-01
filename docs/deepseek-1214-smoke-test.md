# Smoke test ao vivo — DeepSeek V4.1 Flash 1214 (pós-compilação)

Guia executável do teste ao vivo que será rodado automaticamente pelo agente
depois da compilação. Os testes herméticos desta entrega validam o serializador;
este roteiro fecha as lacunas de **parser e roteador do servidor real** com
~5 requisições curtas (custo bem abaixo de US$ 0,01).

## Decisões e premissas (observações incorporadas)

- **`multimodalSystemRole=unsupported` permanece permanente.** É o que bate com
  a especificação atual: na Chat Completions o `system.content` é string (texto
  simples); na Messages API o `system` é texto/blocos de texto/`null`; na
  Responses `input_file` é restrito a mensagens `user` (e `developer` é tratado
  como system no `deepseek-flash`). Forçar mídia só em `user` ou em resultado de
  ferramenta evita 400 entre protocolos e protege o prefixo textual imutável do
  cache SWA. **Este teste não deve alterar esse fato.** Só muda com caso de uso
  real que exija imagem no system prompt.
- **Amostragem (`deepseek-flash`):**
  - thinking: `temperature` é ignorado; `top_p` abaixo de 0.95 é elevado a 0.95.
  - non-thinking (`reasoning_effort: "none"` ou `thinking: { type: "disabled" }`):
    `top_p` fica travado em 1.0 e `temperature` é o único controle ativo, com
    padrão 1.0.
- **Bug conhecido do checkpoint 1214 (guardar no A/B de temperature):** em
  non-thinking com `temperature=0` e prompt muito curto (abaixo de ~28 tokens
  totais) **sem formato explícito** (health-checks, roteadores curtos,
  classificadores mínimos), há corrupção determinística dos primeiros tokens de
  saída. O bug desaparece com system prompt substantivo (acima dessa faixa) ou
  instrução explícita de formato. **O A/B de temperature só roda com o system
  prompt real do harness (ou formato explícito); nunca com ping mínimo “hi”.**

## Pré-condições

- Compilação concluída (`npm run build` / `check`) sem falhas.
- Credencial DeepSeek disponível no ambiente/settings do teste (direto:
  `deepseek-flash`; opcional via gateway: `deepseek/deepseek-v4.1-flash-1214`).
  A chave **não** pode aparecer em logs, prompts ou artefatos.
- Workspace temporário para qualquer teste por sessão (não usar dados reais do
  projeto).
- Rotas cobertas por este roteiro (o que o DsCode usa): **Responses** (default
  do DeepSeek direto) e **Chat** (override
  `DSCODE_DEEPSEEK_RESPONSES=0|false|off|chat|completions`, e OpenRouter).
  Anthropic nativo fica fora do escopo do harness atual.
- Teto de custo do roteiro: **< US$ 0,01** no total; `max_tokens` baixo
  (256–1024) em todas as chamadas; registrar tokens e custo observados.

## Roteiro (execução automática após compilação)

O agente executa os passos abaixo com um script `tsx` efêmero (cliente oficial
OpenAI compatível / `buildResponsesRequest` do repositório quando precisar
capturar o corpo exato) e registra o resultado na tabela final. Nunca logar
chave; sanitizar o que for salvo.

### T1 — Loop de parallel tool_calls + passback de reasoning_content

1. Turno 1 (thinking `high`): pedir leitura de 2 arquivos do workspace
   temporário em **uma única mensagem com 2 `tool_calls`** (ou induzir a título
   pelo prompt “call both reads in parallel”) com `tools` declarados; deixar
   `tool_choice` ausente/`"auto"` (o DsCode nunca envia `tool_choice`
   restritivo).
2. Turno 2: devolver a mensagem do assistente **integralmente** (incluindo o
   `reasoning_content`/item `reasoning`) + os dois resultados de tool e repetir
   a requisição.
3. Critérios de aceite:
   - Turno 2 **não** retorna HTTP 400 (o caso clássico é reasoning_content
     descartado no passback ou pareamento de tool_call inválido);
   - `tool_choice: "auto"` não provoca erro;
   - resposta do turno 2 é coerente com os dois resultados.
4. Registrar: status HTTP, `usage` de ambos os turnos, presença de raciocínio.

### T2 — Cache hit real com system mid-conversation

1. Montar prefixo fixo (system + user) e rodar 2 turnos append-only, sem
   mutação de topo; registrar `prompt_cache_hit_tokens` do turno 2.
2. Turno 3: manter o mesmo histórico e **anexar uma mensagem `role: "system"`
   após os resultados de ferramenta** (réplica do notice de runtime + nota de
   anexo do DsCode).
3. Critérios de aceite:
   - turno 2: `prompt_cache_hit_tokens > 0` (cache de prefixo realmente ativo);
   - turno 3: hit continua > 0 / cresce no prefixo compartilhado — o append no
     tail não pode zerar o cache do prefixo.
4. Registrar os dois valores e o tamanho do contexto.

### T3 — Precedência do desligamento de thinking

1. Enviar em non-thinking pela rota escolhida (Responses: `reasoning.effort =
   "none"`; Chat: `thinking: { type: "disabled" }` + `reasoning_effort: "none"`
   conforme a política do DsCode) uma pergunta curta com **formato explícito**
   (para não cair no bug de contexto curto do 1214).
2. Critérios de aceite:
   - resposta 200 sem `reasoning_content`/item de raciocínio (ausente ou nulo);
   - se o provedor reportar tokens de reasoning na `usage`, estes são ausentes
     ou zero;
   - registrar qual das duas chaves o provedor honrou. API oficial e hosts
     terceiros (ex.: OpenRouter) podem diferir: anotar o host testado e não
     generalizar.
3. Opcional (mesmo custo): repetir na rota alternativa e comparar.

### T4 — A/B de temperature em non-thinking (tarefas auxiliares do harness)

1. Alvos do A/B: (a) compactação/resumo de histórico (`effort` do harness),
   (b) classificação/roteamento (JSON estrito), (c) protocolo compacto/auxiliar.
2. Condições obrigatórias: **system prompt real (substantivo)** ou instrução
   explícita de formato em todas as rodadas; nunca prompt mínimo “hi”.
   Comparar `temperature=1.0` (padrão do provedor) vs `0.2` (e opcionalmente
   `0.0`) com 3 repetições por condição e amostras equivalentes.
3. Critérios de aceite/registro:
   - nenhuma corrupção de tokens iniciais (sintoma do bug do 1214);
   - JSON 100% parseável e aderente ao schema nas tarefas de JSON estrito;
   - retenção factual do resumo de compactação (mesma lista de pontos-chave);
   - tokens/latência por condição.
4. **Não alterar o default do harness** com base neste teste; os números
   alimentam a decisão futura (default atual permanece).
5. Guarda extra: se qualquer condição com prompt < ~28 tokens e sem formato for
   necessária, não usar `temperature=0` — replicar o bug corrompe o teste.

### T5 — Visão intercalada (user e tool_result)

1. Gerar/obter uma imagem PNG pequena com característica conhecida (ex.: cor
   sólida/texto) e enviar:
   - `user` com `input_image` (Responses) / `image_url` (Chat);
   - depois de um `function_call`/`tool_call` fictício de “read”, o resultado
     como `function_call_output.output = [{type:"input_text"...},
     {type:"input_image"...}]` (Responses) ou `tool.content` array com
     `image_url` (Chat).
2. Critérios de aceite:
   - HTTP 200 nas duas posições (user e tool_result);
   - a resposta descreve corretamente a característica da imagem (prova de que o
     parser/roteador entregou a imagem ao modelo);
   - nenhuma imagem em mensagem `system` (o fato `multimodalSystemRole=unsupported`
     permanece; Pro não testado para imagem).
3. Opcional: repetir na rota que estiver ativa para o 1214 via OpenRouter
   (Chat) para registrar a diferença.

## Regras de falha (o que fazer se um passo falhar)

| Passo | Falha típica | Ação |
|---|---|---|
| T1 | HTTP 400 no turno 2 | investigar passback de reasoning e pareamento de tool_calls no adaptador/conversor dono da rota; não mexer na spec; registrar `requestId` e corpo sanitizado |
| T2 | `prompt_cache_hit_tokens = 0` | procurar mutação de prefixo (topo do prompt, lista de tools, timestamp, ordem); conferir telemetria de cache do DsCode |
| T3 | Raciocínio ainda presente com thinking desligado | identificar qual chave o host honra e corrigir a política na família (`deepseek-thinking-policy`), não no teste |
| T4 | Tokens corrompidos ou JSON inválido | registrar condição exata (prompt curto? temperature? formato?); manter default atual; usar somente system prompt real em novas rodadas |
| T5 | 400 com imagem | validar MIME suportado (PNG/JPEG/GIF/WebP), posição (user/tool_result, nunca system) e rota; não enfraquecer `multimodalSystemRole=unsupported` |

## Registro de resultado (execução de 25/12/2026)

Ambiente: API direta `https://api.deepseek.com`, modelo `deepseek-flash`
(instância `DS441-FLASH-ANDRE`), requests construídos pelos próprios builders do
harness (`DeepSeekProvider.buildWireRequest`), rota Responses (padrão) e rota
Chat via override `DSCODE_DEEPSEEK_RESPONSES=chat`. A rota gateway/OpenRouter não
foi exercitada nesta rodada.

| Item | Rota/host | Status | Evidência sanitizada | Observação |
|---|---|---|---|---|
| T1 parallel + reasoning passback | Responses + Chat / api.deepseek.com | PASS | 2 `tool_calls` paralelos no turno 1; turno 2 HTTP 200; resposta com `ALPHA-TOKEN-771` e `BETA-TOKEN-882`; `tool_choice` ausente do corpo | no Chat o turno 1 não gerou reasoning (0 tokens); o passback não-vazio ficou coberto em T1b |
| T1b passback de reasoning não-vazio | Responses + Chat / api.deepseek.com | PASS | Responses: item `reasoning` com `reasoning_text` não vazio no `input`; Chat: `reasoning_content` não vazio; turno 2 HTTP 200 e `TOTAL=3138` | fecha o risco de descarte de reasoning não vazio no passback |
| T2 cache hit + system mid-conversation | Chat (`prompt_cache_hit_tokens`) | PASS | hit `256 → 2688 → 2432` (prompt do turno 1 = 2555 tokens); turno 3 com 2 mensagens `system` no wire (índices 0 e 8) | o append de `system` no tail não zera o cache do prefixo; no Responses (suplementar) `cached_tokens` `128 → 384 → 512` |
| T3 thinking disable | Responses + Chat / api.deepseek.com | PASS | controlo thinking-on: 111 tokens de reasoning (Responses) e 84 (Chat); `reasoning.effort="none"` → 0; `thinking:{type:"disabled"}` → 0 | a chave honrada é `thinking.type` (Chat) e `reasoning.effort` (Responses); `reasoning_effort:"none"` com `thinking:{type:"enabled"}` **não** desligava (103 tokens) → política corrigida em `deepseek-provider` |
| T4 temperature A/B (auxiliares) | Chat (non-thinking) | PASS | 18/18 chamadas HTTP 200; JSON 100% parseável e aderente (compactação, roteamento, protocolo compacto); fatos retidos; `1.0` vs `0.2` (3 repetições) | nenhuma corrupção de tokens iniciais; default do harness inalterado |
| T5 visão intercalada | Responses + Chat / api.deepseek.com | PASS | imagem em `user` (`input_image`/`image_url`) → "Vermelho"; imagem em `tool_result` (`function_call_output.output` com `input_image`) → "vermelho" | no Responses o `tool_result` com imagem **falhava no build** (`deepseek-responses-contract-error`) → corrigido no adaptador; nada em `system` |

- Custo total observado: **US$ 0,0028** (49 respostas com `usage`, 32 004 tokens
  de entrada dos quais 18 176 em cache, 2 742 de saída; teto < US$ 0,01).
- Veredito: **PASS** (após as duas correções abaixo).

## Defeitos encontrados e corrigidos na execução

1. **[P1 — T5, rota Responses] Imagem em resultado de ferramenta quebrava o build
   do request.** O conversor compartilhado emite a forma Chat para resultado de
   ferramenta com anexo (array `text` + `image_url`) e descarta `contentParams`;
   o adaptador Responses exigia `content` string e lançava
   `deepseek-responses-contract-error: field=messages[N].content`. Como Responses
   é a rota padrão do DeepSeek, qualquer turno cujo histórico contenha um
   `tool` com imagem (ex.: `read` de imagem) falhava. Correção na autoridade da
   wire Responses (`src/common/openai-responses-adapter.ts`): array de conteúdo é
   projetado para `function_call_output.output` (`input_text` + `input_image`),
   o mesmo shape documentado já usado para `contentParams`. Teste de regressão em
   `tests/deepseek-p1-vision-responses-prefix.test.ts`.

2. **[P1 — T3, rota Chat] `reasoning_effort: "none"` não desligava o raciocínio.**
   Com `thinking: { type: "enabled" }` + `reasoning_effort: "none"`, o endpoint
   continuou raciocinando (103 tokens). A rota Chat honra `thinking.type`; a rota
   Responses já tratava `effort "none"` como desligamento explícito. Correção na
   política da família (`src/providers/deepseek-provider.ts`): `effort "none"`
   emite `thinking: { type: "disabled" }` e omite `reasoning_effort`. Teste de
   regressão em `tests/deepseek-p1-vision-responses-prefix.test.ts`.

Pendências/limitações desta execução: rota OpenRouter (gateway) não exercitada;
`deepseek-v4-pro` não testado para imagem (sem visão por especificação); A/B de
temperature não altera o default do harness.

## Complemento — consolidação arquitetural (2026-12-27)

- **Identidade por revisão:** Flash base, 1017 e 1214 são identidades
  comportamentais independentes na autoridade da família; `deepseek-flash` é o
  alias móvel direto atual do 1214 e nenhum slug explicitamente selecionado de
  outra revisão é convertido para 1214. O 1214 permanece na rota conservadora
  Chat no OpenRouter (`responsesProven=false`); nada migra compulsoriamente para
  Responses.
- **Capacidades por identidade:** visão e deferred tool search (client-executed)
  pertencem ao Flash registrado; Pro não herda e nome parecido não autoriza
  capacidade. O tool search continua exigindo rota Responses e o interruptor
  `openaiToolSearch`; Chat não recebe estruturas de Responses.
- **Reasoning:** a tradução (`minimal→low`, `medium/xhigh→high`, `max→max`)
  ocorre ANTES da validação no vocabulário do modelo em Chat direto, Responses
  direto e OpenRouter Chat. Em Chat direto o envelope é `thinking.type` +
  `reasoning_effort`; desligado explícito emite `thinking.type=disabled` sem
  esforço contraditório. Em Responses, `reasoning.effort`.
- **Sampling:** em Responses direto, `temperature` é preservado em non-thinking
  e suprimido com thinking ativo; ausente permanece ausente. `top_p` não ganhou
  interface nova: nenhum caminho legítimo de configuração existe hoje; o
  endpoint aplica sua própria política (thinking eleva <0.95 a 0.95; non-thinking
  trava em 1.0).
- **Continuidade:** `reasoning_content` textual mantém o comportamento legado
  válido (históricos antigos de todas as famílias); quando há proveniência, ela
  precisa conferir com provider e revisão comportamental. No OpenRouter Chat,
  `reasoning_details` é capturado integralmente e só é reemitido quando existe
  proveniência compatível (provider, modelo/revisão, protocolo, rota/credencial/
  instância/endpoint) e a rota declara a capacidade; origem ausente ou incompatível
  não reemite o bloco estruturado (nem duplica em `reasoning_content`), mantendo
  conteúdo, tool_calls e resultados. A evidência é documental + transporte
  simulado, **não** homologação ao vivo.
- **Journal de ferramentas:** a chave de idempotência usa a ocorrência
  (callId + hash dos argumentos + sessão + identidade da rota efetiva), estável
  entre retries mesmo com o contador de passo avançando; a política é decidida
  pelo modelo EFETIVO do turno (matriz/failover incluídos), pela autoridade de
  identidade registrada, nunca pelo modelo global; retomada após autorização
  preserva modelo/rota efetivos persistidos no turno pendente; nova chamada
  legítima com mesmos argumentos tem novo callId e executa normalmente; mudança
  posterior de revisão do workspace não reaplica ocorrência concluída; falha
  conhecida reexecuta como falha, resultado desconhecido usa a recuperação
  existente e não vira sucesso.
- **Cache:** evidência CACHE-1..7 em teste hermético sobre o payload final
  (`tests/deepseek-cache-prefix-evidence.test.ts`); nenhuma requisição extra de
  aquecimento é emitida e nenhum `prompt_cache_key` é enviado à API direta.
