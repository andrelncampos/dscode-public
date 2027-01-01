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

**Assistente de programação no terminal, com múltiplos modelos e desenvolvimento orientado a especificações.**

<br/>
</div>

O **DsCode** é um assistente de programação que roda no seu terminal. Ele conversa com modelos de diferentes provedores — DeepSeek, OpenAI, Anthropic, Gemini, GLM, Muse Spark e modelos locais — e usa ferramentas para ler, editar, executar e validar código no seu projeto.

Além do chat, o DsCode traz um fluxo de **desenvolvimento orientado a especificações (SDD)**: você descreve o objetivo, o DsCode planeja, implementa e valida — e você decide quando pedir uma auditoria formal. O código e os testes do seu projeto continuam sendo a fonte de verdade.

---

## Comece por aqui

| Eu quero... | Vá para... |
| --- | --- |
| Instalar o DsCode | [Instalação](#instalação) · [Manual de instalação](docs/installation.md) ([English](docs/installation_en.md)) |
| Aprender a usar no dia a dia | [Guia de uso](docs/manual/guia.md) ([English](docs/manual/guia_en.md)) |
| Ler o manual completo | [Manual do usuário](docs/manual/README.md) ([English](docs/manual/README_en.md)) |
| Configurar modelo, chaves e permissões | [Configuração](#configuração) · [docs/configuration.md](docs/configuration.md) |
| Ver todos os comandos | [Comandos essenciais](#comandos-essenciais) — ou digite `/` dentro do DsCode |
| Resolver um problema | [Solução de problemas](#solução-de-problemas) |

> Dentro do DsCode, digite `/manual` (ou `?` → **Manual**) para ler o manual sem sair do terminal. `Tab` alterna entre português e inglês.

## Instalação

Rode um comando. Não precisa de administrador nem de Node.js. Depois, abra um novo terminal, entre na pasta do seu projeto e digite `dscode`.

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.ps1 | iex
```

**Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.sh | sh
```

Ele baixa a versão mais recente, confere o SHA-256 e deixa o comando `dscode` disponível em qualquer terminal, inclusive para o Claude Code. Rodar de novo atualiza. Para desfazer: `dscode --uninstall`.

**Instalar à mão.** Baixe o pacote na **[página de releases](https://github.com/andrelncampos/dscode-public/releases)**:

| Sistema       | Arquivo                          |
| ------------- | -------------------------------- |
| Windows (x64) | `dscode-vX.Y.Z-windows-x64.zip`  |
| Linux (x64)   | `dscode-vX.Y.Z-linux-x64.tar.gz` |

**macOS:** ainda não há binário publicado nem homologação nessa plataforma; o caminho disponível é o build local (abaixo).

1. Extraia o arquivo em uma pasta definitiva: é dela que o programa vai rodar.
2. Abra um terminal nessa pasta e rode `.\dscode --install` (Windows) ou `./dscode --install` (Linux).
3. Abra um novo terminal e confirme:

```bash
dscode --version
dscode --self-check
```

O binário oficial é autocontido: **não é necessário ter Node.js instalado** para usá-lo. O DsCode verifica atualizações automaticamente ao iniciar (ou sob demanda com `dscode --update`) e só instala um pacote cujo SHA-256 confere com o `checksums.txt` da release.

> **Desenvolvimento / build local:** para usar um build do repositório como comando global independente do checkout, execute `npm run install:local` (requer Node.js 24+ e `npm install`). Diagnóstico, recuperação e detalhes em [docs/installation.md](docs/installation.md).

### Linha de comando

| Uso | O que faz |
| --- | --- |
| `dscode` | Abre a TUI interativa no diretório atual. |
| `dscode -p "<texto>"` ou `dscode --prompt "<texto>"` | Abre a TUI com o prompt já preenchido. |
| `dscode --continue` | Abre a última conversa deste projeto. |
| `dscode --run "<pedido>"` ou `--run -` | Executa um pedido sem abrir a interface (CI, scripts); `-` lê o pedido da entrada padrão. |
| `dscode --sdd <comando>` | Conferências e status do SDD para outro agente, como o Claude Code. Não usa modelo nem chave. |
| `dscode --quickstart` | Abre direto o tour interativo pelo pipeline SDD. |
| `dscode --audit` | Modo auditoria segura: não executa comandos de shell e não grava arquivos fora de `.dscode`. |
| `dscode --install` | Deixa o comando `dscode` disponível em qualquer terminal, sem administrador. `--uninstall` desfaz. |
| `dscode --version` ou `-v` | Mostra versão, Node e plataforma. |
| `dscode --self-check` | Verifica a integridade da instalação, assets e provedores de validação. |
| `dscode --settings-lock-status` | Diagnostica os locks de configuração (somente leitura). |
| `dscode --settings-lock-recover` | Recupera locks de configuração comprovadamente abandonados. |
| `dscode --update` | Verifica atualizações e instala a mais recente. |
| `dscode --help` ou `-h` | Mostra a ajuda com as flags e os atalhos da TUI. |

**Sem interface (`--run`).** Aceita um pedido em texto, `/spec-pipe` ou uma etapa do SDD. A resposta final sai na saída padrão e os avisos na saída de erro. Como ninguém pode aprovar nada durante a execução, cadastre o modelo e libere as permissões antes, por exemplo com `trust.tools.bash.approved = true` em `.dscode/settings.json`.

```bash
dscode --run "corrija o teste que está falhando em src/soma.test.ts"
(echo "Revise este diff:"; git diff) | dscode --audit --run -
```

Com `--json`, a saída padrão traz um único objeto JSON: `status` (`done`, `failed`, `not-configured` ou `needs-answer`), `exitCode`, `answer`, `error`, `pending`, `sessionId`, `model`, `usage` e `durationMs`. `usage` fica nulo nas etapas do SDD.

**Testar os modelos cadastrados.** `dscode --run "/model-test-all"` faz um pedido real a cada cadastro ativo, em uma pasta temporária: ler um arquivo, gravar outro e responder. São chamadas cobradas pelo provedor. Para testar só um, informe o nome: `"/model-test-all <cadastro>"`.

**No dia a dia.** Em `/model`, `T` liga ou desliga tool calls e `M` liga ou desliga imagens do modelo em foco; `X` exclui o cadastro (se ele for global, os outros projetos que o usam ficam sem modelo até escolherem outro). Ao salvar uma chave, o DsCode confere com o provedor se ela é aceita, sem gerar texto nem cobrar; o cadastro fica salvo de qualquer forma. Enquanto o modelo responde, digite o próximo pedido e aperte `Enter`: ele fica na fila e é enviado quando a resposta terminar bem. Editar o texto tira da fila.

Códigos de saída: `0` concluído; `1` falhou ou o pedido é inválido; `2` falta configurar o modelo; `3` precisava de uma resposta ou permissão, inclusive a do shell em uma etapa do SDD.

---

## Primeiro uso

### 1. Configure seu modelo

Rode `dscode` dentro do projeto. No primeiro uso, digite `/model` e escolha **Adicionar modelo** na aba **Modelos**; o cadastro segue as opções numeradas (nuvem, OpenRouter ou local), testa o modelo e grava a credencial **cifrada** em `.dscode/settings.json`. A cifra evita a exposição acidental em texto puro, mas usa uma chave embutida no produto: trate o `settings.json` como arquivo secreto e não o compartilhe. Para ajuda a qualquer momento, use `?` (atalhos, comandos e Manual) e `/quickstart` para o tour guiado.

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

Sem modelo configurado, o DsCode abre normalmente e mostra um aviso persistente guiando você para `/model-add`. O primeiro modelo cadastrado já fica em uso; para trocar depois, abra `/model`, escolha outro e aperte `Enter`.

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

## Manual do usuário

O manual cobre o uso diário, o fluxo SDD e a configuração com detalhe. Os capítulos são independentes e podem ser lidos em qualquer ordem.

| Capítulo | O que responde | English |
| --- | --- | --- |
| [Guia de uso](docs/manual/guia.md) | Qual caminho seguir pelo seu objetivo, dicas do dia a dia e perguntas frequentes. | [Usage guide](docs/manual/guia_en.md) |
| [Jornadas](docs/manual/jornadas.md) | As etapas de uso na ordem em que você as encontra. | [Journeys](docs/manual/jornadas_en.md) |
| [Receitas objetivas](docs/manual/receitas.md) | Objetivos de ponta a ponta, com pré-requisitos, passos e critério de conclusão. | [Recipes](docs/manual/receitas_en.md) |
| [Fluxo Delivery-First](docs/manual/delivery-first.md) | O que "entregue" garante, o que é impedimento ou pendência e por que a certificação é separada. | [Delivery-First](docs/manual/delivery-first_en.md) |
| [Glossário](docs/manual/glossario.md) | O significado de cada termo usado no manual. | [Glossary](docs/manual/glossario_en.md) |

Documentação de apoio:

| Tema | Documento |
| --- | --- |
| Instalação, diagnóstico e recuperação | [docs/installation.md](docs/installation.md) ([English](docs/installation_en.md)) |
| Configuração (todas as chaves) | [docs/configuration.md](docs/configuration.md) |
| Permissões e confirmações | [docs/permission.md](docs/permission.md) ([English](docs/permission_en.md)) |
| Servidores MCP | [docs/mcp.md](docs/mcp.md) ([English](docs/mcp_en.md)) |
| Notificações ao fim do turno | [docs/notify.md](docs/notify.md) ([English](docs/notify_en.md)) |
| Auditoria `/spec-test` | [docs/spec-test.md](docs/spec-test.md) ([English](docs/spec-test_en.md)) |
| Estabilização `/spec-stabilize` | [docs/spec-stabilize.md](docs/spec-stabilize.md) ([English](docs/spec-stabilize_en.md)) |
| Política de execução e custo | [docs/execution-policy.md](docs/execution-policy.md) ([English](docs/execution-policy_en.md)) |
| Qwen 3.8 27B local com vLLM | [docs/qwen38-vllm-local-operations.md](docs/qwen38-vllm-local-operations.md) |
| Muse Glimmer 1.5 30B local com vLLM | [docs/muse-glimmer-15-vllm-local-operations.md](docs/muse-glimmer-15-vllm-local-operations.md) |
| DeepSeek V4.1 Flash 1214 (smoke e consolidação) | [docs/deepseek-1214-smoke-test.md](docs/deepseek-1214-smoke-test.md) |

---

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

| Capacidade              | O que faz                                                                                              |
| ----------------------- | ------------------------------------------------------------------------------------------------------ |
| **Pipeline SDD**        | Planejar → especificar → implementar; revisar e auditar sob solicitação                                |
| **Multi-provedor**      | DeepSeek V4/V4.1, OpenAI GPT, Anthropic Claude, Google Gemini, Z.AI GLM, Muse Spark, Ollama/vLLM local |
| **Stack-agnostic**      | TypeScript, .NET, Python, Go, Rust, Java e mais pelo mesmo caminho de validação                        |
| **Skills como agentes** | Subagentes isolados com modelo, tools e thinking próprios                                              |
| **MCP nativo**          | Conecte bancos, navegadores e APIs externas                                                            |
| **Steering**            | Regras persistentes que a IA segue em todas as sessões                                                 |

---

## Como o SDD do DsCode trabalha

O SDD do DsCode existe para **entregar software**, não para colecionar formalidades. Ele planeja o necessário, implementa, valida o que é proporcional e encerra com um resultado claro — mesmo quando sobram pendências.

> **Delivery-first:** o `/spec-pipe` executa `spec-new → spec-implement` e entrega o trabalho efetivo. Ele não roda `/spec-test` automaticamente e não exige `audited` para concluir. A auditoria e a estabilização são atos explícitos e opcionais do usuário: `/spec-stabilize` revisa e corrige código entregue sem certificar; `/spec-test` diagnostica a implementação e só concede `audited` com conformidade comprovada. Consulte o [Fluxo Delivery-First](docs/manual/delivery-first.md), o [Guia de uso](docs/manual/guia.md) e o [AGENTS.md](AGENTS.md). Não confunda código escrito com spec certificada.

**NONSTOP é o comportamento normal.** Um teste que falhou, um critério textual que não foi encontrado ou um documento que divergiu da implementação não interrompem o trabalho por si só: geram diagnóstico, uma correção limitada quando é acionável, e continuam. Parar é reservado a impedimentos reais — segurança, permissão, integridade, cancelamento explícito do usuário ou impossibilidade de executar com segurança.

**Validação proporcional.** Durante a implementação o agente faz checagens locais e roda os testes ligados à mudança. Nenhuma invocação de implementação — `/spec-pipe` ou `/spec-implement` direto — executa o bundle de qualidade, a suíte direcionada ou os comandos declarados por tarefa como fechamento. Esses comandos continuam disponíveis como ação explícita do desenvolvedor (CI, hook de push) e dentro do `/spec-test`. Para revisar e corrigir o que já foi entregue existe `/spec-stabilize`: ele é **opcional e seletivo** — use em specs críticas ou complexas, com suspeita de defeito, ou antes de auditar —, corrige e reavalia, e nunca certifica. O [Guia de uso](docs/manual/guia.md) traz a tabela de decisão.

**Aprovação do shell antes de começar.** As etapas do SDD rodam sem poder perguntar nada. Por isso, se o shell ainda não foi aprovado no projeto, o DsCode pergunta **antes** de iniciar: você pode permitir só nesta execução, na sessão ou sempre no projeto. Se negar, o SDD não começa.

**Três resultados terminais** para `/spec-pipe`:

| Resultado                 | O que significa                                                                                   |
| ------------------------- | ------------------------------------------------------------------------------------------------- |
| `COMPLETED`               | Todas as tarefas implementadas e persistidas, sem pendência registrada                            |
| `COMPLETED_WITH_WARNINGS` | Trabalho entregue, com pendências, verificações omitidas ou tarefas pendentes claramente listadas |
| `BLOCKED`                 | Impedimento obrigatório — segurança, integridade, permissão, cancelamento ou runtime inutilizável |

**Uma ou várias specs.** `/spec-pipe` aceita `4210`, `4210,4220,4230` ou `4210..4270` (intervalo interpretado na ordem canônica do roadmap). A seleção é validada contra o roadmap **antes** de qualquer etapa rodar. Com mais de uma spec, a invocação executa uma por vez e encerra com **um único resultado terminal** derivado da seleção; specs que falharam, que foram bloqueadas por impedimento obrigatório ou que nunca chegaram a rodar são nomeadas no relatório.

Nenhum dos três resultados depende de `audited`: o resultado descreve a **implementação**. Quando quiser a auditoria rigorosa, rode `/spec-test <n>`: ele é a única autoridade que concede `audited`, e só com conformidade comprovada; quando encontra problemas, preserva `implemented` e grava um relatório que o `/spec-plan` pode consumir. Detalhes em [docs/spec-test.md](docs/spec-test.md) e [docs/spec-stabilize.md](docs/spec-stabilize.md).

**Agnóstico de stack.** Prettier, ESLint, TypeScript e npm não são requisitos universais: os validadores são escolhidos pela stack realmente detectada. Projetos .NET, Java, Python, Go, Rust, Delphi e outros seguem o mesmo caminho.

---

## Usar com o Claude Code

Dá para alternar entre o Claude Code e o DsCode no mesmo projeto: por exemplo, continuar aqui com um modelo mais barato quando o crédito de lá acabar. O roadmap, as specs e os documentos de `management/` são os mesmos.

Ao abrir um projeto que tem `management/roadmap.md`, o DsCode procura o Claude Code no computador (`~/.claude`) ou no projeto (`.claude/`). Se encontrar, cria:

- skills com os mesmos nomes dos comandos daqui: `/spec-plan`, `/spec-new`, `/spec-implement`, `/spec-pipe` e `/spec-list`;
- `.claude/rules/dscode.md`, com as regras de cada documento de `management/`;
- em `.claude/settings.json`, o bloqueio de leitura das chaves e conversas guardadas em `.dscode/`.

As skills chamam `dscode --sdd`, que entrega as instruções da etapa, confere o resultado e só então muda o status. Isso não usa IA nem chave, mas o comando `dscode` precisa funcionar no terminal; se não funcionar, rode `dscode --install` uma vez e reabra o Claude Code. Cada ferramenta anota em `management/cross-session/handoff.md` onde parou.

`/spec-test` e `/spec-stabilize` existem só no DsCode. Trabalhe em uma spec com uma ferramenta por vez. Um arquivo que você editar em `.claude/` não é mais atualizado pelo DsCode. Para não criar nada, use `"claudeCodeIntegration": false` em `.dscode/settings.json`.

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

Digite `/` no prompt para ver os comandos principais. Aqui estão os que você mais vai usar:

| Comando                                     | Descrição                                                                                                                      |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `/new`                                      | Nova conversa — zera o contexto                                                                                                |
| `/model`                                    | Trocar entre os modelos disponíveis e abrir Modelos e Esquemas matriciais (cadastrar o primeiro motor quando limpo)            |
| `/quickstart`                               | Tour interativo pelo pipeline SDD; o guia completo fica em `?` → Manual                                                        |
| `/spec-plan`                                | Planejar novas funcionalidades com specs                                                                                       |
| `/spec-pipe <n>`                            | Entrega SDD: new → implement (sem certificação automática)                                                                     |
| [`/spec-test`](docs/spec-test.md)           | Opcional, sob solicitação: auditoria diagnóstica independente; concede `audited` só com conformidade comprovada                |
| [`/spec-stabilize`](docs/spec-stabilize.md) | Opcional e seletivo: revisa e corrige a implementação entregue até estabilizar; **nunca certifica**                            |
| `/init`                                     | Criar `AGENTS.md` com instruções para a IA                                                                                     |
| `/steering-add`                             | Adicionar regra que a IA segue em todas as sessões                                                                             |
| `/budget`                                   | Ver custo acumulado do projeto por modelo e timezone                                                                           |
| `/context`                                  | Ver contexto efetivo por sessão/rota, limites, compactação, tokens, custo e cache                                              |
| `/docs-search <termo>`                      | Consultar documentação técnica atualizada (Exa)                                                                                |
| `/sdd`                                      | Configurar o pipeline SDD (depth, cascade) sem editar JSON                                                                     |

> O menu do `/` mostra só os principais. Digite uma parte do nome para achar qualquer outro (ex.: `/notes`), pressione `?` com o campo vazio para ver todos por grupo ou use `/manual` para o manual de utilização.

---

## Configuração

O `settings.json` é **esparso**: só o que você declarar existe; todo o resto usa o default. Ele fica em `.dscode/settings.json`, é ignorado pelo Git (o DsCode cria `.dscode/.gitignore`, que só deixa de fora as skills do projeto) e não pode ser alterado por um turno da IA.

| Chave                      | Para que serve                                          | Exemplo                               |
| -------------------------- | ------------------------------------------------------- | ------------------------------------- |
| `model` / `modelInstance`  | Modelo ativo e instância fixada                         | `"deepseek-flash"`                    |
| `modelInstances`           | Credenciais cifradas, provider e prioridade de failover | veja acima                            |
| `maxTokens`                | Teto de tokens de saída                                 | `128000`                              |
| `reasoningEffort`          | Profundidade de raciocínio                              | `"max"`                               |
| `permissions`              | `allow` / `deny` / `ask` / `defaultMode` por escopo     | `{"deny":["mcp"]}`                    |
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

Servidores MCP ficam em `.dscode/mcp.json` — a chave `mcpServers` no `settings.json` é legada e ignorada. O gerenciamento normal é pela central `/mcp` (cadastrar, importar JSON, editar, credenciais, testar conexão, ativar/desativar e excluir), também acessível pela área MCP de `/settings`; a edição manual do arquivo continua suportada para usuários avançados (veja [docs/mcp.md](docs/mcp.md)). Permissões por escopo e opções do prompt de confirmação estão em [docs/permission.md](docs/permission.md); a notificação por script ao fim do turno está em [docs/notify.md](docs/notify.md).

Use `/settings` para descobrir todas as chaves públicas: filtro Todas / Personalizadas / Não personalizadas (`Ctrl+F`), detalhe navegável da chave (`Ctrl+D`), valor padrão, configurado, efetivo e origem, restauração ao padrão (`Ctrl+R`) e geração dos arquivos de referência (`Ctrl+G`). A restauração remove a personalização — nunca grava o default. `Ctrl+G` produz `.dscode/settings.schema.json` (autocompletar e validar no editor) e `.dscode/settings.reference.jsonc` (catálogo comentado); nenhum dos dois é lido pelo motor. Veja [docs/configuration.md](docs/configuration.md#411-generated-reference-files).

A leitura não é confinada nem protegida: as ferramentas de leitura podem consultar qualquer arquivo ou diretório local que o processo consiga abrir, inclusive em outros projetos, sem cadastrar pastas e sem ocultar conteúdo. **O que a IA lê é enviado ao modelo configurado** — inclusive arquivos como `.env`. Para exigir confirmação ou bloquear leituras, use `permissions` com o escopo `read-in-cwd` (veja [docs/permission.md](docs/permission.md)). Atenção: um comando de shell pode exercer qualquer escopo, então negar `read-in-cwd`, `write-in-cwd`, `delete-in-cwd`, `query-git-log`, `mutate-git-log` ou `network` bloqueia **todos** os comandos de shell; para apenas confirmar antes, use `ask`. A gravação continua confinada à raiz canônica do workspace; shell, snapshots, artefatos, índices e políticas do harness não ganham acesso. `/trusted-roots-add`, `/trusted-roots-list` e `/trusted-roots-remove` continuam administrando a preferência legada sem alterar essas decisões.

Sem um esquema associado à operação, o DsCode usa o modelo e o nível de thinking selecionado na matriz, inclusive em todas as etapas do `/spec-pipe`, na compactação e nas chamadas de apoio. Perfis SDD legados não substituem a seleção. Para mudar o nível por etapa, vincule um esquema e configure o nível nele; vincular um esquema sem nível explícito não altera o thinking do modelo que executa a etapa.

### Política de execução

O DsCode é **AI-first, capability-first, cache-first e financeiramente independente**: preços, tarifas e orçamentos são informação para o humano e nunca selecionam, limitam, degradam, reordenam ou interrompem uma execução. A única exceção é a escolha de qual endpoint do OpenRouter atende o modelo que você já selecionou (`/endpoint-measure`, `/endpoint-choice` e `/openrouter-adjust`), que considera o custo projetado. Veja [docs/execution-policy.md](docs/execution-policy.md).

**Referência completa:** [docs/configuration.md](docs/configuration.md) — tipo, default e efeito das chaves, os sub-schemas (`modelInstances`, `modelPricing`, `engineEscalation`, `sdd.validationExecution`), precedência e receitas. Modelos como GPT‑6.2 Sol ficam disponíveis em `/model`; o cache de prompt da OpenAI (`openaiPromptCache`, `openaiPromptCacheTtl`) é configurado no projeto e documentado nessa referência.

---

## Skills e agentes autônomos

Skills são guias em Markdown que ensinam a IA a trabalhar de um jeito específico. O DsCode carrega skills de 3 fontes:

| Local                              | Uso                                                                                                                          |
| ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `templates/skills/` (built-in)     | 6 skills embutidas — 3 permanentes sempre carregadas no prefixo (`karpathy-guidelines`, `project-structure`, `sdd-workflow`); as demais sob demanda; o nome das permanentes é reservado e não pode ser substituído por skill local |
| `./.dscode/skills/<nome>/SKILL.md` | Skills do projeto (maior precedência)                                                                                        |
| `./.agents/skills/<nome>/SKILL.md` | Skills do projeto (compatibilidade)                                                                                          |

Skills podem rodar como **agentes autônomos** (`mode: agent`) — cada um com seu próprio modelo, ferramentas e thinking, executando em sandbox sem poluir o contexto principal. O subagente recebe o corpo completo das instruções do `SKILL.md` (separado dos metadados de configuração), a lista validada de recursos complementares e apenas as ferramentas declaradas; capacidades MCP são restritas aos servidores pertencentes à própria skill. O `mcp.json` empacotado na skill só é ativado enquanto a skill estiver vigente.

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
| `name` | não | `[A-Za-z0-9_-]`, 1–64 | Nome canônico exibido e usado em ferramentas; sem ele, vale o nome da pasta. |
| `description` | não | texto | Finalidade da skill, exibida no seletor; não ativa a skill sozinha. |
| `keywords` | não | lista de palavras/expressões | Gatilhos explícitos de ativação automática (palavra/expressão completa, sem distinção de caixa ou acentos). |
| `inclusion` | não | `auto` (padrão) ou `manual` | `manual` mantém a skill fora do carregamento automático; ela entra só quando você a seleciona com `/skills`, `#nome` ou `/skill enable <nome>`. |
| `mode` | não | `prompt` (padrão) ou `agent` | `agent` executa a skill como subagente isolado. |
| `tools` | sim em `mode: agent` | lista não vazia | Ferramentas disponíveis ao subagente. Configuração inválida é diagnosticada e a skill fica indisponível (não é convertida silenciosamente para `prompt`); ferramenta inexistente gera erro da skill. |
| `model` | não | id ou chave de instância | Preferência declarada do subagente; a matriz de operações continua sendo a autoridade efetiva e uma divergência vira diagnóstico. |
| `thinking` | não | `enabled` ou `disabled` | Preferência de thinking do subagente; a matriz continua efetiva e divergência é diagnosticada. |
| `maxTurns` | não | inteiro positivo | Limite de turnos do subagente (padrão 50). |
| `timeout` | não | inteiro positivo (ms) | Tempo máximo do subagente (padrão 300000). |
| `steering` | não | lista de regras de política MCP | Cada regra tem a forma `- MCP: <ação> mcp__<padrão>`, com ação `allow`, `ask` ou `deny`, aplicada enquanto a skill está ativa. |

### Ativação e ciclo de vida

- **Automática:** a skill `auto` entra quando o prompt contém o nome canônico ou uma `keywords` declarada como palavra/expressão completa (Unicode, acentos e caixa normalizados). A descrição não é usada como gatilho palavra a palavra.
- **Manual:** use `/skills` ou `#nome` na mensagem; a skill manual só entra ao ser selecionada/ativada.
- **Desativação:** `/skill disable <nome>` remove as instruções ativas das próximas requisições sem apagar o histórico da conversa nem alterar mensagens humanas. A ativação/desativação é isolada por sessão; execuções técnicas do SDD não herdam skills nem MCP da conversa principal.
- **Carregado significa ativo:** `isLoaded` indica evidência efetiva de instruções no contexto da sessão (ou template permanente no prefixo canônico), nunca apenas descoberta. Skills inválidas permanecem listadas para diagnóstico, mas não são executáveis.
- **Alterações:** o catálogo é revalidado nas fronteiras seguras; mudanças semânticas (inclusive de ferramentas/MCP) atualizam o catálogo congelado de ferramentas, e alterações sem efeito semântico não o invalidam.
- **Skills locais não substituem políticas do produto:** o contrato normativo do `AGENTS.md` e os templates permanentes continuam obrigatórios.

### Gerenciamento pela TUI

Use `/skill` para gerenciar o catálogo no projeto:

| Comando | Efeito |
| --- | --- |
| `/skill list` | Lista skills com origem, modo, inclusão e estado (active, available, disabled, integrated, invalid). |
| `/skill show <nome>` | Exibe descrição, configuração e instruções. |
| `/skill create <nome> [descrição]` | Cria `./.dscode/skills/<nome>/SKILL.md` (skill manual). |
| `/skill edit <nome>` | Mostra o caminho da skill local para editar com o próprio DsCode ou editor externo. |
| `/skill import <caminho>` | Importa `SKILL.md` ou diretório de skill para `./.dscode/skills/<nome>/` com validação, confinamento e detecção de colisão; scripts e `mcp.json` não são importados nem executados. |
| `/skill enable <nome>` / `/skill disable <nome>` | Ativa/desativa a skill na sessão corrente. |
| `/skill delete <nome> --confirm` | Exclui uma skill local do projeto; exige confirmação explícita e nunca remove templates built-in/stacks. |
| `/skill refresh` | Recarrega o catálogo. |

A criação e a importação gravam somente em diretórios autorizados do projeto (`./.dscode/skills/`), nunca nos diretórios imutáveis da instalação. A pasta da skill pode ter também um `mcp.json` local no mesmo formato de `{ "servers": { ... } }`; esses servidores existem apenas enquanto a skill está ativa, não sobrescrevem a configuração explícita do projeto e são removidos quando a última skill é desativada (veja [docs/mcp.md](docs/mcp.md)).

### Central de Skills

`/skills` e `/skill` sem argumentos abrem a mesma **Central de Skills** na TUI: liste e busque skills por nome, descrição ou palavras-chave, veja detalhes e instruções completas com rolagem, crie ou edite sem escrever YAML, importe de um caminho (inclusive com espaços e aspas) ou de conteúdo colado, duplique, ative/desative na conversa, selecione para a próxima mensagem, exclua com confirmação segura e recarregue o catálogo. A visualização do documento original permite reparar skills inválidas; conflitos de edição externa são detectados e nunca sobrescritos. Importar analisa antes de confirmar, avisa sobre recursos complementares (`scripts`, `mcp.json`) que não serão copiados e nunca executa conteúdo. Templates permanentes e stacks continuam protegidos contra edição/exclusão; duplicar não transfere ferramentas, credenciais, confiança, MCP ou steering. O texto, as imagens e as skills já selecionadas no prompt são preservados ao abrir e retornar da Central. Os subcomandos textuais de `/skill` continuam disponíveis para automação.

### Skills de stack

O DsCode detecta stacks do projeto por arquivos/extensões e os disponibiliza como skills integradas. Detecção não equivale a carregamento: o conteúdo da stack entra no contexto pelo fluxo normal de ativação. Use `/stack-list` para listar, `/stack-db <sqlserver|postgres|mysql>` para ativar uma stack de banco e `/stack-init <nome>` para criar um template de skill local no projeto (nunca no diretório de instalação). Desative qualquer stack com `/skill disable <nome>`.


---

## Segurança

| Prática                                   | Por quê                                                       |
| ----------------------------------------- | ------------------------------------------------------------- |
| **Revise comandos antes de permitir**     | A IA pode sugerir `rm`, `sudo` ou acesso à rede               |
| **Faça commit antes de tarefas grandes**  | `git reset --hard` desfaz tudo se algo der errado             |
| **Revise os diffs**                       | O DsCode mostra cada alteração — a IA pode errar              |
| **Nunca comite nem compartilhe `settings.json`** | Contém sua chave de API, e a cifra não a protege de quem tem o arquivo e o DsCode (o `.dscode/.gitignore` criado pelo DsCode já o exclui) |
| **Restrinja leituras se houver segredos no projeto** | A leitura é livre por padrão e o conteúdo lido vai para o modelo |
| **Use branch separada para experimentos** | `git checkout -b experimento-ia` antes de mudanças arriscadas |

Permissões, confirmações e modos de execução estão em [docs/permission.md](docs/permission.md); para reportar vulnerabilidades, consulte [SECURITY.md](SECURITY.md).

---

## Solução de problemas

| Sintoma | O que fazer |
| --- | --- |
| `dscode` não é encontrado no terminal | Abra um novo terminal. Se continuar, abra um terminal na pasta do DsCode e rode `.\dscode --install` (Windows) ou `./dscode --install` (Linux). Detalhes em [docs/installation.md](docs/installation.md). |
| `Cannot find module ... dist/cli.js` | Uma instalação antiga via `npm link` apontava para o checkout de desenvolvimento. Use o binário oficial ou reinstale com `npm run install:local`; veja [docs/installation.md](docs/installation.md). |
| `dscode --self-check` reporta arquivo ausente ou instalação incompleta | Reinstale o binário da release; em build local, execute `npm run install:local`. |
| Nenhum modelo configurado | Digite `/model-add` (nuvem, OpenRouter ou endpoint local). |
| Preciso ver o que aconteceu em uma sessão | Use `/report session active` e consulte os logs em `.dscode/logs/`. |
| Dúvida sobre um comando ou atalho | Pressione `?` dentro do DsCode, leia `/manual` ou execute `dscode --help`. |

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

---

<!-- LINK GROUP -->

[github-license-link]: https://github.com/andrelncampos/dscode-public/blob/master/LICENSE
[github-license-shield]: https://img.shields.io/github/license/andrelncampos/dscode-public?color=4d6BFE&labelColor=black&style=flat-square
[github-stars-link]: https://github.com/andrelncampos/dscode-public/stargazers
[github-stars-shield]: https://img.shields.io/github/stars/andrelncampos/dscode-public?color=yellow&labelColor=black&style=flat-square
