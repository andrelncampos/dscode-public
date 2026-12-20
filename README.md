<div align="center">

**🌐 Idioma:** Português | [English](docs/i18n/README.en.md) | [Español](docs/i18n/README.es.md) | [简体中文](docs/i18n/README.zh-Hans.md) | [हिन्दी](docs/i18n/README.hi.md)

</div>

<br/>

<div align="center">
<br/>
<br/>
<p align="center">
  <img src='https://avatars.githubusercontent.com/u/118287711?s=200&v=4' width='100' alt="DsCode"/>
</p>
<h1>DsCode</h1>

[![][github-license-shield]][github-license-link]
[![][github-stars-shield]][github-stars-link]

**Assistente de programação no terminal, com suporte a múltiplos modelos e ferramentas de desenvolvimento orientado a especificações.**

<br/>
</div>

O **DsCode** é um assistente de programação que roda no terminal. Ele integra modelos de diferentes provedores — como DeepSeek, OpenAI, Anthropic, Gemini, GLM, Muse Spark e modelos locais — para analisar, revisar e escrever código no projeto. Os modelos disponíveis dependem da configuração e da versão instalada. Para Qwen 3.8 27B local com vLLM, consulte o [guia de configuração e homologação no GB10](docs/qwen38-vllm-local-operations.md).

O DsCode oferece ferramentas de planejamento orientado a especificações (SDD), implementação, validação e auditoria. A arquitetura SDD v21 integra essas capacidades em **um ciclo único de engenharia**, no qual erros de compilação e testes retornam ao mesmo executor até a correção, dentro de limites seguros. A certificação permanece determinística e depende de evidências reais; o agente não aprova suas próprias alterações. O motor v21 está ativo; a homologação operacional de ponta a ponta em `/spec-pipe` real foi executada em 04/11/2026 com as specs 3900 e 3910, ambas encerradas em `implemented`. A certificação `audited` não foi executada nessas specs: ela continua sendo um ato explícito de auditoria.

---

> **Manual do usuário:** comece pelo [Guia de uso](docs/manual/guia.md) ([English](docs/manual/guia_en.md)) ou pelo [manual completo](docs/manual/README.md) — jornadas, receitas, fluxo Delivery-First e glossário. Dentro da TUI, digite `/manual` ou pressione `?` e escolha **Manual**; os caminhos exibidos são relativos à instalação do DsCode.

## Principais capacidades

```mermaid
flowchart LR
    P["/spec-plan<br/>Planeja"] --> N["/spec-new<br/>Especifica"]
    N --> I["/spec-implement<br/>Implementa, valida e corrige"]
    I --> D["Entrega<br/>implemented"]
    D -. "opcional, seletivo" .-> S["/spec-stabilize<br/>Revisa e corrige"]
    D -. "opcional, sob solicitação" .-> T["/spec-test<br/>Audita e certifica"]
    T -- "Conformidade comprovada" --> A["audited"]
    T -. "Achados: insumo do próximo /spec-plan" .-> P
```

> **Delivery-first:** o `/spec-pipe` executa `spec-new → spec-implement` e entrega o trabalho efetivo. Ele **não** roda `/spec-test` automaticamente e **não** exige `audited` para concluir. A auditoria e a estabilização são atos explícitos e opcionais do usuário: `/spec-stabilize` revisa e corrige código entregue sem certificar; `/spec-test` diagnostica a implementação e só concede `audited` com conformidade comprovada. Consulte o [AGENTS.md](AGENTS.md) e o [Guia de uso](docs/manual/guia.md). Não confunda código escrito com spec certificada.

**Política de qualidade:** continuar implementação e correção quando houver trabalho seguro; pausar somente quando recursos ou segurança exigirem; declarar `audited` apenas com aceitação verificada. Falhas reais não são ocultadas.

| Capacidade              | O que faz                                                                                              | Por que nenhum outro tem                                                                                  |
| ----------------------- | ------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------- |
| **Pipeline SDD**        | Planejar → especificar → implementar; auditar sob solicitação                                          | Entrega primeiro: um ciclo de implementação e correção, com auditoria baseada em provas quando solicitada |
| **Multi-provedor**      | DeepSeek V4/V4.1, OpenAI GPT, Anthropic Claude, Google Gemini, Z.AI GLM, Muse Spark, Ollama/vLLM local | Troque de provedor sem alterar uma linha de configuração; chaves por projeto, migração automática         |
| **Stack-agnostic**      | TypeScript, .NET, Python e mais pelo mesmo caminho de validação                                        | O gate não julga sua linguagem — valida o documento e roda seus testes                                    |
| **Skills como agentes** | Subagentes isolados com modelo, tools e thinking próprios                                              | Cada skill roda em sandbox — não polui o contexto principal                                               |
| **MCP nativo**          | Conecte bancos, navegadores e APIs externas                                                            | Integrado nas 3 camadas: skills, specs e TUI                                                              |
| **Steering**            | Regras persistentes que a IA segue em todas as sessões                                                 | Controle granular: adicione, liste, altere e remova regras por posição                                    |

---

**GPT‑6.2 Sol:** disponível em `/model`, com reasoning padrão `medium`, sem substituir o Sol 6.1 nem alterar o modelo padrão. Na OpenAI direta, reutiliza Responses e o cache existente: instruções estáveis no início de `input` como `developer`, breakpoints explícitos quando `openaiPromptCache` está habilitado e TTL configurável (`30m` ou `12h`, `openaiPromptCacheTtl`). O cache implícito do provedor não exige habilitar essa opção. Ferramentas exigem Responses; `flex` não é suportado. O modo stateless preserva a ordem original de texto, reasoning criptografado e ferramentas, sem ativar armazenamento no servidor; edições no prefixo ou mudanças na configuração que produziu a resposta invalidam o estado dependente. Trocas entre versões não reutilizam estado opaco de reasoning. A taxa de cache depende do prefixo e da disponibilidade do provedor; não há prewarm artificial.

## Como o SDD do DsCode trabalha

O SDD do DsCode existe para **entregar software**, não para colecionar formalidades. Ele planeja o necessário, implementa, valida o que é proporcional e encerra com um resultado claro — mesmo quando sobram pendências.

**NONSTOP é o comportamento normal.** Um teste que falhou, um critério textual que não foi encontrado ou um documento que divergiu da implementação não interrompem o trabalho por si só: geram diagnóstico, uma correção limitada quando é acionável, e continuam. Parar é reservado a impedimentos reais — segurança, permissão, integridade, cancelamento explícito do usuário ou impossibilidade de executar com segurança.

**Validação proporcional.** Durante a implementação o agente faz checagens locais e roda os testes ligados à mudança. Nenhuma invocação de implementação — `/spec-pipe` ou `/spec-implement` direto — executa o bundle de qualidade, a suíte direcionada ou os comandos declarados por tarefa como fechamento: o fato registrado é `not-applicable`, nada é adiado e nada é recuperado ao encerrar (ADR-032/ADR-039). Esses comandos continuam disponíveis como ação explícita do desenvolvedor (CI, hook de push) e dentro do `/spec-test`. Para revisar e corrigir o que já foi entregue existe `/spec-stabilize`: ele é **opcional e seletivo** — use em specs críticas ou complexas, com suspeita de defeito, ou antes de auditar —, corrige e reavalia, e nunca certifica. O [Guia de uso](docs/manual/guia.md) traz a tabela de decisão.

**Três resultados terminais** para `/spec-pipe`:

**Uma ou várias specs.** `/spec-pipe` aceita `4210`, `4210,4220,4230` ou `4210..4270` (intervalo interpretado na ordem canônica do roadmap). A seleção é validada contra o roadmap **antes** de qualquer etapa rodar. Com mais de uma spec, a invocação executa uma por vez e encerra com **um único resultado terminal** derivado da seleção; specs que falharam, que foram bloqueadas por impedimento obrigatório ou que nunca chegaram a rodar são nomeadas no relatório. Um cancelamento (Esc) ou um impedimento obrigatório interrompe o lote; uma falha funcional não interrompe.

| Resultado                 | O que significa                                                                                   |
| ------------------------- | ------------------------------------------------------------------------------------------------- |
| `COMPLETED`               | Todas as tarefas implementadas e persistidas, sem pendência registrada                            |
| `COMPLETED_WITH_WARNINGS` | Trabalho entregue, com pendências, verificações omitidas ou tarefas pendentes claramente listadas |
| `BLOCKED`                 | Impedimento obrigatório — segurança, integridade, permissão, cancelamento ou runtime inutilizável |

Nenhum dos três depende de `audited`: o resultado descreve a **implementação**. O `/spec-pipe` executa `spec-new → spec-implement` e **entrega**; ele não roda `/spec-test` automaticamente. Quando quiser a auditoria rigorosa, rode `/spec-test <n>`: ele é a única autoridade que concede `audited`, e só com conformidade comprovada; quando encontra problemas, preserva `implemented` e grava um relatório que o `/spec-plan` pode consumir.

**Não é obrigatório rodar `/spec-stabilize` em toda spec entregue.** Ele é opcional e seletivo: use em specs críticas ou complexas, com suspeita de defeito, ou antes de uma auditoria ou release importante. Quando usar os dois, estabilize antes de auditar — a estabilização pode alterar código e o `/spec-test` deve avaliar a versão final.

**O pipe não gasta tempo tentando se certificar.** `/spec-pipe` não executa o bundle de qualidade, a suíte direcionada nem os comandos de validação declarados por tarefa: nada é adiado, nada precisa ser recuperado ao encerrar, e o fato registrado é `not-applicable`. Critérios textuais, obrigações não comprovadas e divergência documental entram no relatório como pendências nomeadas e não vetam a entrega nem reabrem tarefa concluída. `/spec-test` mantém a auditoria rigorosa; ele não corrige código nem reabre tarefas, e não executá-lo nunca é apresentado como aprovação.

**Cancelamento transacional no `/spec-test`.** Cancelar uma auditoria com `Esc` devolve `cancelled` sem gravar certificação: um sinal já abortado na entrada não adquire lease, não roda gate nem grava intenção, e um aborto depois dos gates não certifica trabalho interrompido. Depois que a intenção `transition-pending` é persistida, nenhum caminho a apaga — a recuperação convergente devolve o estado realmente observado. Os recibos terminais formam um conjunto fechado, documentado em [docs/spec-test.md](docs/spec-test.md), e nenhum recibo novo é criado.

**Política única de implementação.** `/spec-pipe` e `/spec-implement` direto entregam sob a mesma política: sem veto funcional, sem certificação automática, sem bundle de qualidade como condição de avanço. A invocação escolhe orquestração (o pipe roda também o `spec-new`), nunca rigor — mesmos executor, mesma autoridade de selagem e mesmo estado durável. O rigor pertence ao `/spec-test`, que é a autoridade exclusiva de `audited` e roda apenas quando solicitado.

**Agnóstico de stack.** Prettier, ESLint, TypeScript e npm não são requisitos universais: os validadores são escolhidos pela stack realmente detectada. Projetos .NET, Java, Python, Go, Rust, Delphi e outros seguem o mesmo caminho.

**Estado de implantação.** O motor está ativo e homologado nos gates determinísticos (`check`, `build` e suíte afetada). A homologação operacional em `/spec-pipe` real foi executada em 04/11/2026 com as specs 3900 e 3910, ambas encerradas em `implemented`; a entrega não concede `audited`, e a certificação permanece uma auditoria explícita (`/spec-test`), não executada nessas specs. Contrato v20 parseável continua suportado; o contrato v21 ativo é declarado em modo `v21-guidance`. Detalhe normativo em [AGENTS.md](AGENTS.md). Na validação Node com plano `selected`, `passed` só é creditado com evidência estruturada por arquivo que atravessa backend e gate — stdout é diagnóstico e nunca vira prova, a identidade cobre bootstrap e a entrada `import` do loader, e o transporte tolera caminho não-regular, saída excessiva, timeout e cancelamento. Esse harness dirigido foi executado neste checkout em Windows, com `bundle` validando a identidade do runner.

---

## Instalação

Baixe o binário na **[página de releases](https://github.com/andrelncampos/dscode-public/releases)**. O `package.json` do snapshot examinado declara **[Node.js 24+](https://nodejs.org)**. A homologação-alvo da reforma é **Node.js 26**, mas a alteração do requisito mínimo depende de decisão e validação separadas.

| Sistema       | Arquivo                          |
| ------------- | -------------------------------- |
| Windows (x64) | `dscode-vX.Y.Z-windows-x64.zip`  |
| Linux (x64)   | `dscode-vX.Y.Z-linux-x64.tar.gz` |

Extraia e execute `./dscode`. O DsCode verifica atualizações automaticamente ao iniciar.

Para usar um build local de desenvolvimento como comando global independente do checkout, execute `npm run install:local` no repositório. Diagnóstico, recuperação e o fluxo de instalação local estão em [docs/installation.md](docs/installation.md).

### Linha de comando

| Uso | O que faz |
| --- | --- |
| `dscode` | Abre a TUI interativa no diretório atual. |
| `dscode -p "<texto>"` ou `dscode --prompt "<texto>"` | Abre a TUI com o prompt já preenchido. |
| `dscode --quickstart` | Abre direto o tour interativo pelo pipeline SDD. |
| `dscode --audit` | Modo auditoria segura: não executa comandos de shell e não grava arquivos fora de `.dscode`. |
| `dscode --version` ou `-v` | Mostra versão, Node e plataforma. |
| `dscode --self-check` | Verifica os assets instalados e os provedores de validação. |
| `dscode --update` | Verifica atualizações e instala a mais recente. |
| `dscode --help` ou `-h` | Mostra a ajuda com as flags e os atalhos da TUI. |

---

## Primeiro uso

### 1. Configure sua chave

Rode `dscode` dentro do projeto. No primeiro uso, digite `/model` e escolha **Adicionar modelo** na aba **Modelos**; o cadastro segue as opções numeradas (nuvem, OpenRouter ou local), testa o modelo e grava a credencial **cifrada** em `.dscode/settings.json` — nunca em texto puro. Para ajuda a qualquer momento, use `?` (atalhos, comandos e Manual) e `/quickstart` para o tour guiado.

Modelos, endpoints e credenciais de LLM vivem sempre no arquivo do projeto; não existe camada global para eles. A única exceção é a configuração do serviço externo de pesquisa (`docs`), que pode ser herdada de `~/.dscode/settings.json` quando o projeto não declara o bloco. Exemplo de configuração do projeto:

```json
{
  "model": "deepseek-flash",
  "modelInstance": "minha-instancia",
  "modelInstances": {
    "minha-instancia": {
      "name": "minha-instancia",
      "modelId": "deepseek-flash",
      "provider": "deepseek",
      "apiKey": "aes256:...",
      "apiKeyEncrypted": true,
      "priority": 1
    }
  }
}
```

Sem modelo configurado, o DsCode abre normalmente e mostra um aviso persistente guiando você para `/model` (aba **Modelos**, **Adicionar modelo**).

### 2. Abra seu projeto e inicie

```bash
cd /caminho/do/seu/projeto
dscode
```

### 3. Faça o tour interativo

Digite `/quickstart` para um tour. O tour apresenta os comandos e um projeto de exemplo. A conclusão automática das specs depende do comportamento da versão instalada.

Ou execute `dscode --quickstart` para pular direto para o tour.

Para ir além do tour, abra o [Guia de uso](docs/manual/guia.md): ele traz caminhos por objetivo, dicas de uso diário, quando seguir, estabilizar ou auditar, e perguntas frequentes. O [manual completo](docs/manual/README.md) fica disponível dentro da TUI em `?` → **Manual**.

---

## Configuração

O `settings.json` é **esparso**: só o que você declarar existe; todo o resto usa o default. Ele fica em `.dscode/settings.json`, é ignorado pelo Git e não pode ser alterado por um turno da IA.

| Chave                      | Para que serve                                          | Exemplo                               |
| -------------------------- | ------------------------------------------------------- | ------------------------------------- |
| `model` / `modelInstance`  | Modelo ativo e instância fixada                         | `"deepseek-flash"`                    |
| `modelInstances`           | Credenciais cifradas, provider e prioridade de failover | veja acima                            |
| `maxTokens`                | Teto de tokens de saída                                 | `128000`                              |
| `reasoningEffort`          | Profundidade de raciocínio                              | `"max"`                               |
| `permissions`              | `allow` / `deny` / `ask` / `defaultMode` por escopo     | `{"deny":["mutate-git-log"]}`         |
| `trust.tools`              | Aprovação persistente de uma ferramenta                 | `{"bash":{"approved":true}}`          |
| `trustedReadRoots`         | Lista legada; não controla a leitura local dedicada     | `["/srv/docs"]`                       |
| `memory`                   | Retenção e limites do histórico                         | `{"recentTurns":10}`                  |
| `budget`                   | Alerta de custo diário/mensal (não bloqueia)            | `{"dailyLimit":5}`                    |
| `sdd.profile`              | Perfil legado; não altera a rota de execução            | `"economic"`                          |
| `sdd.validationExecution`  | Autoriza validação no host                              | `{"allowTrustedLocalExecution":true}` |
| `sdd.autonomousCorrection` | Correção autônoma no `/spec-pipe`                       | `true`                                |
| `cacheMode`                | Consciência de cache de prefixo                         | `"strict"`                            |
| `terminalTitleTemplate`    | Título do terminal                                      | `"{{cwd}}"`                           |
| `locale`                   | Idioma da interface                                     | `"pt"`                                |

Servidores MCP ficam em `.dscode/mcp.json` — a chave `mcpServers` no `settings.json` é legada e ignorada (veja [docs/mcp.md](docs/mcp.md)). Permissões por escopo e opções do prompt de confirmação estão em [docs/permission.md](docs/permission.md); a notificação por script ao fim do turno está em [docs/notify.md](docs/notify.md).

Use `/settings` para descobrir todas as chaves públicas: filtro Todas / Personalizadas / Não personalizadas (`Ctrl+F`), detalhe navegável da chave (`Ctrl+D`), valor padrão, configurado, efetivo e origem, restauração ao padrão (`Ctrl+R`) e geração dos arquivos de referência (`Ctrl+G`). A restauração remove a personalização — nunca grava o default. `Ctrl+G` produz `.dscode/settings.schema.json` (autocompletar e validar no editor) e `.dscode/settings.reference.jsonc` (catálogo comentado); nenhum dos dois é lido pelo motor. Veja [docs/configuration.md](docs/configuration.md#411-generated-reference-files).

As ferramentas de leitura local dedicada podem consultar arquivos e diretórios verificados em outros projetos ou volumes locais, sem cadastrar pastas. As permissões independentes continuam em vigor, credenciais dedicadas são bloqueadas e valores sensíveis em configurações são protegidos. A gravação continua confinada à raiz canônica do workspace; shell, snapshots, artefatos, índices e políticas do harness não ganham acesso. `/trusted-roots-add`, `/trusted-roots-list` e `/trusted-roots-remove` continuam administrando a preferência legada sem alterar essas decisões.

Sem um esquema associado à operação, o DsCode usa o modelo e o nível de thinking selecionado na matriz, inclusive em todas as etapas do `/spec-pipe`, na compactação e nas chamadas de apoio. Perfis SDD legados não substituem a seleção. Para mudar o nível por etapa, vincule um esquema e configure o nível nele; vincular um esquema sem nível explícito não altera o thinking do modelo que executa a etapa.

### Política de execução

O DsCode é **AI-first, capability-first, cache-first e financeiramente
independente**: preços, tarifas e orçamentos são informação para o humano e
nunca selecionam, limitam, degradam, reordenam ou interrompem uma execução.
Veja [docs/execution-policy.md](docs/execution-policy.md).

**Referência completa:** [docs/configuration.md](docs/configuration.md) — tipo, default e efeito das 75 chaves, os sub-schemas (`modelInstances`, `modelPricing`, `engineEscalation`, `sdd.validationExecution`), precedência e receitas. As chaves menos usadas no dia a dia (flags `openai*`, governança SDD, custo, memória detalhada, confiança de MCP) ficam lá, não aqui.

---

## Exemplos do que você pode fazer

| Tarefa                  | Digite no prompt                                                      |
| ----------------------- | --------------------------------------------------------------------- |
| **Entender um projeto** | "Explique a arquitetura deste projeto em 3 frases."                   |
| **Revisar código**      | "Revise as alterações do último commit antes de eu fazer push."       |
| **Implementar feature** | "Adicione validação de email ao formulário em `src/form.ts`."         |
| **Refatorar**           | "Simplifique a função `processData()` sem mudar o comportamento."     |
| **Investigar bug**      | "Analise este stack trace e encontre a causa."                        |
| **Criar testes**        | "Crie testes unitários para `validateUser()` em `src/validators.ts`." |
| **Planejar features**   | `/spec-plan` — descreva o que quer e a IA cria specs completas.       |
| **Criar regras**        | `/steering-add sempre use português para responder`                   |

---

## Comandos essenciais

Digite `/` no prompt para ver o menu completo. Aqui estão os que você mais vai usar:

| Comando                                     | Descrição                                                                                                                      |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `/new`                                      | Nova conversa — zera o contexto                                                                                                |
| `/model`                                    | Trocar entre os modelos disponíveis (DeepSeek, OpenAI, Anthropic, Gemini, GLM, Muse Spark, locais)                             |
|                                             | Abrir Modelos e Esquemas matriciais (cadastrar primeiro motor quando limpo)                                                    |
| `/quickstart`                               | Tour interativo pelo pipeline SDD; o guia completo fica em `?` → Manual                                                        |
| `/spec-plan`                                | Planejar novas funcionalidades com specs                                                                                       |
| `/spec-pipe <n>`                            | Entrega SDD: new → implement (sem certificação automática)                                                                     |
| [`/spec-test`](docs/spec-test.md)           | Opcional, sob solicitação: auditoria diagnóstica independente; concede `audited` só com conformidade comprovada                |
| [`/spec-stabilize`](docs/spec-stabilize.md) | Opcional e seletivo: revisa e corrige a implementação entregue até estabilizar (com `proofs` revalidados); **nunca certifica** |
| `/init`                                     | Criar `AGENTS.md` com instruções para a IA                                                                                     |
| `/steering-add`                             | Adicionar regra que a IA segue em todas as sessões                                                                             |
| `/budget`                                   | Ver custo acumulado do projeto por modelo e timezone                                                                           |
| `/context`                                  | Ver tokens, custo e cache da sessão                                                                                            |
| `/docs-search <termo>`                      | Consultar documentação técnica atualizada (Exa)                                                                                |
| `/sdd`                                      | Configurar o pipeline SDD (depth, cascade) sem editar JSON                                                                     |

> Digite `/` no prompt para abrir o menu completo de comandos — incluindo gestão de modelos, notas, MCP e skills — e use `/manual` para o manual de utilização.

---

## Skills e agentes autônomos

Skills são guias em Markdown que ensinam a IA a trabalhar de um jeito específico. O DsCode carrega skills de 3 fontes:

| Local                              | Uso                                                                                                                          |
| ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `templates/skills/` (built-in)     | 6 skills embutidas — 3 carregadas sempre (`karpathy-guidelines`, `project-structure`, `sdd-workflow`); as demais sob demanda |
| `./.dscode/skills/<nome>/SKILL.md` | Skills do projeto (maior precedência)                                                                                        |
| `./.agents/skills/<nome>/SKILL.md` | Skills do projeto (compatibilidade)                                                                                          |

Skills podem rodar como **agentes autônomos** (`mode: agent`) — cada um com seu próprio modelo, ferramentas e thinking, executando em sandbox sem poluir o contexto principal.

```yaml
# Exemplo: .agents/skills/reviewer/SKILL.md
name: reviewer
description: Revisa código em busca de bugs
mode: agent
model: deepseek-flash
tools: [read, grep, glob, bash]
```

Campos reconhecidos no frontmatter do `SKILL.md`:

| Campo | Obrigatório | Valores | Efeito |
| --- | --- | --- | --- |
| `name` | não | texto | Nome exibido; sem ele, vale o nome da pasta. |
| `description` | não | texto | Resumo mostrado no seletor e usado para carregar a skill por palavras-chave. |
| `inclusion` | não | `auto` (padrão) ou `manual` | `manual` mantém a skill fora do carregamento automático; ela entra só quando você a seleciona com `/skills`. |
| `mode` | não | `prompt` (padrão) ou `agent` | `agent` executa a skill como subagente isolado. |
| `tools` | sim em `mode: agent` | lista | Ferramentas disponíveis ao subagente; lista ausente ou inválida devolve a skill para `prompt`. Ferramenta declarada que não existe no runtime gera erro da skill. |
| `model` | não | id ou chave de instância | Modelo declarado do subagente; a matriz ativa resolve a instância executora e uma divergência vira diagnóstico. |
| `thinking` | não | `enabled` ou `disabled` | Preferência de thinking do subagente; divergência é diagnosticada sem rejeitar a execução. |
| `maxTurns` | não | inteiro positivo | Limite de turnos do subagente (padrão 50). |
| `timeout` | não | inteiro positivo (ms) | Tempo máximo do subagente (padrão 300000). |
| `steering` | não | lista de regras de política MCP | Cada regra tem a forma `- MCP: <ação> mcp__<padrão>`, com ação `allow`, `ask` ou `deny`, aplicada enquanto a skill está carregada. |

A pasta da skill pode ter também um `mcp.json` local no mesmo formato de `{ "servers": { ... } }`; esses servidores existem apenas enquanto a skill está em uso (veja [docs/mcp.md](docs/mcp.md)).

---

## Segurança

| Prática                                   | Por quê                                                       |
| ----------------------------------------- | ------------------------------------------------------------- |
| **Revise comandos antes de permitir**     | A IA pode sugerir `rm`, `sudo` ou acesso à rede               |
| **Faça commit antes de tarefas grandes**  | `git reset --hard` desfaz tudo se algo der errado             |
| **Revise os diffs**                       | O DsCode mostra cada alteração — a IA pode errar              |
| **Nunca comite `settings.json`**          | Contém sua chave de API (o `.gitignore` já exclui)            |
| **Use branch separada para experimentos** | `git checkout -b experimento-ia` antes de mudanças arriscadas |

---

## Licença e origem

**DsCode é distribuído sob a licença MIT.** Os binários e demais artefatos públicos podem ser usados, copiados, redistribuídos, modificados, sublicenciados e vendidos sem cobrança de royalties — para uso pessoal, acadêmico, profissional ou comercial.

DsCode é um software de código-fonte fechado com distribuições executáveis disponibilizadas sob a licença MIT. O código-fonte das modificações específicas do DsCode não integra a distribuição pública. Por esse motivo, o DsCode não é apresentado como software de código aberto.

**Permissões da MIT (binários distribuídos):**

- ✅ Uso pessoal, acadêmico, profissional e comercial
- ✅ Redistribuição e espelhamento
- ✅ Sublicenciamento e venda
- ✅ Inclusão em produtos e artefatos científicos
- ✅ Benchmarking e publicação de resultados
- ✅ Modificação do artefato distribuído, quando tecnicamente possível

Este projeto deriva de [DeepCode (lessweb/deepcode-cli)](https://github.com/lessweb/deepcode-cli), originalmente licenciado sob MIT. O aviso de copyright original é preservado em [LICENSE](LICENSE) e [NOTICE](NOTICE). Consulte [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) para a relação completa de componentes e licenças.

---

## Canais oficiais

| Canal        | Link                                                                                                       |
| ------------ | ---------------------------------------------------------------------------------------------------------- |
| **GitHub**   | [github.com/andrelncampos/dscode-public](https://github.com/andrelncampos/dscode-public)                                 |
| **Releases** | [github.com/andrelncampos/dscode-public/releases](https://github.com/andrelncampos/dscode-public/releases) |
| **Issues**   | [github.com/andrelncampos/dscode-public/issues](https://github.com/andrelncampos/dscode-public/issues)                   |

⚠️ Instale o DsCode **apenas** pelos canais oficiais acima. Não confie em versões de sites de terceiros.

### Publicação (mantenedor)

```bash
node scripts/release-prepare.mjs X.Y.Z   # versão + notas
npm run release:publish                  # valida o recibo local e publica no repositório público
```

O comando exige `gh` autenticado e recibo PASS do preflight local (Windows x64 + WSL, Node 24) para a árvore de `origin/main`; a versão e as notas vêm do próprio commit de `origin/main` (branch atual ou arquivos locais não interferem). Se o recibo não existir para essa árvore, ele roda o preflight uma vez; depois publica os quatro assets e devolve o link. Detalhes em [docs/RELEASE_GUIDE.md](docs/RELEASE_GUIDE.md).

---

<!-- LINK GROUP -->

[github-license-link]: https://github.com/andrelncampos/dscode-public/blob/master/LICENSE
[github-license-shield]: https://img.shields.io/github/license/andrelncampos/dscode?color=4d6BFE&labelColor=black&style=flat-square
[github-stars-link]: https://github.com/andrelncampos/dscode-public/stargazers
[github-stars-shield]: https://img.shields.io/github/stars/andrelncampos/dscode?color=yellow&labelColor=black&style=flat-square
