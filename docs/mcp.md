# Servidores MCP no DsCode

O DsCode conecta-se a servidores MCP (Model Context Protocol) e expõe suas
ferramentas ao assistente com o nome `mcp__<servidor>__<ferramenta>`, por
exemplo `mcp__github__search_code`. Partes fora de `[A-Za-z0-9_-]` recebem um
sufixo determinístico derivado da identidade original; em colisões cada
identidade mantém o seu nome, de modo que remover um servidor ou ferramenta
nunca transfere o nome (nem a autorização) para outra identidade.

## Onde configurar

Os servidores MCP são configurados por projeto em `.dscode/mcp.json`, na raiz
do projeto. Não existe camada global de servidores MCP. O campo legado
`mcpServers` em `.dscode/settings.json` é ignorado e nunca inicia um servidor.

Precedência quando duas origens usam o mesmo nome: servidor de sessão
(programático, apenas em memória), `.dscode/mcp.json`, especificação do
projeto, skill local e skill embutida. Origem de menor precedência nunca
sobrescreve a de maior precedência. Todas as origens passam pela mesma
validação; uma entrada inválida é rejeitada com diagnóstico e não impede as
demais.

Um `mcp.json` trazido de outra ferramenta, com a chave `mcpServers` no lugar de
`servers`, também é aceito. Quando as duas existem, vale `servers`.

```json
{
  "servers": {
    "local-node": {
      "type": "stdio",
      "command": "node",
      "args": ["tools/mcp-server.mjs"],
      "cwd": ".",
      "env": { "API_TOKEN": "<token>" }
    },
    "local-http": {
      "type": "http",
      "url": "http://127.0.0.1:3000/mcp",
      "headers": { "X-My-Header": "valor" }
    },
    "remote": {
      "type": "http",
      "url": "https://example.invalid/mcp",
      "headers": { "Authorization": "Bearer <token>" }
    }
  }
}
```

## Configuração guiada (central `/mcp`)

Ao escolher **Novo servidor** (ou **Adicionar um servidor** na lista vazia), a central
apresenta quatro opções, com a configuração guiada selecionada primeiro:

1. **Configuração guiada** — recomendada; escolha um perfil e preencha apenas os dados
   que você conhece (endereço, chave, banco, usuário e senha).
2. **Importar configuração JSON** — reaproveita a análise/gravação atômica existentes e
   permite preencher valores pendentes sem editar JSON.
3. **Configuração manual** — o formulário completo para usuários avançados.
4. **Voltar**.

Todas as jornadas convergem para a mesma validação, revisão, gravação em
`.dscode/mcp.json` e gerenciamento da central. A revisão mostra nome, serviço, destino
sem credenciais, estado das credenciais, pendências e ativação, com detalhes técnicos
sanitizados e as ações **Salvar e testar conexão**, **Salvar sem testar**, **Voltar para
edição** e **Cancelar**. Nenhuma conexão, processo ou instalação ocorre durante o
preenchimento ou a revisão.

### Perfis iniciais

- **SmarterASP.NET**: transporte Streamable HTTP em `https://mcp.site4now.net/mcp`, com
  `Authorization: Bearer <chave>`. Peça apenas nome da conexão (padrão `smarterasp`) e a
  chave de API; o cabeçalho, o esquema e a URL são gerados automaticamente. Um prefixo
  `Bearer` colado por engano não é duplicado. Obtenha a chave em Painel SmarterASP.NET →
  Account Settings → Hosting API Keys e prefira credenciais somente de leitura quando
  forem suficientes.
- **DBHub (bancos de dados)**: PostgreSQL, Microsoft SQL Server, MySQL e MariaDB.
  Oferece dados individuais (mapeados para `DB_TYPE`, `DB_HOST`, `DB_PORT`, `DB_NAME`,
  `DB_USER`, `DB_PASSWORD` com portas convencionais editáveis) ou string de conexão
  (`DSN`). `DSN` e `DB_PASSWORD` são confidenciais; DSN e o conjunto `DB_*` não são
  enviados simultaneamente. O padrão usa `npx -y @bytebase/dbhub@2.3.0 --transport stdio`
  (versão explícita verificada) e também aceita uma instalação local existente. A revisão
  avisa que testar com `npx` pode baixar/instalar o pacote e que o handshake MCP não
  comprova acesso ao banco; recomende usuário com privilégio mínimo.
- **HTTP sem autenticação**.
- **HTTP com Bearer Token**: peça apenas o token; `Authorization: Bearer <token>` é gerado
  e o prefixo duplicado é removido.
- **HTTP com chave de API**: sugere `X-API-Key`, aceita o cabeçalho documentado pelo
  serviço e marca a chave como confidencial independentemente do nome do cabeçalho.
- **HTTP personalizado**: endereço e cabeçalhos adicionais, com indicação de confidencial
  por valor.
- **STDIO personalizado**: comando, argumentos, diretório de trabalho e variáveis de
  ambiente/credenciais.

### Formulário manual e autenticação HTTP

O formulário manual também apresenta o campo **Autenticação** (Sem autenticação, Bearer
Token, Chave de API, Personalizada). Bearer pede apenas o token e gera o cabeçalho; Chave
de API pede nome do cabeçalho e valor; Personalizada libera os cabeçalhos adicionais no
editor. Nomes de cabeçalho duplicados por diferença de maiúsculas/minúsculas são
impedidos e cabeçalhos não relacionados à autenticação são preservados. Para configurações
existentes, o esquema é reconhecido apenas quando inequívoco; caso contrário a
configuração é tratada como personalizada sem alterar os valores.

No formulário STDIO, **Credenciais e parâmetros de acesso** aparece diretamente no
formulário (não apenas em configurações avançadas), com a orientação de usar os nomes
informados na documentação do servidor. O editor mantém a possibilidade de adicionar,
editar e remover qualquer variável permitida e permite marcar um valor personalizado como
confidencial.

## Importação orientada ao preenchimento

A importação interpreta o JSON pela autoridade existente (`.dscode/mcp.json` como único
destino). Valores claramente marcadores de exemplo (por exemplo `YOUR_TOKEN`,
`REPLACE_ME`, `<...>`, `env.DB_PASSWORD`, `env.DSN`, `url`) são apresentados como campos
pendentes com rótulos amigáveis e podem ser preenchidos na TUI antes da revisão. Referências
como `${VAR}` **não** são substituídas automaticamente: podem ser interpolação legítima
interpretada pelo servidor; o valor original é preservado a menos que o usuário o
substitua explicitamente. Conteúdo importado nunca é executado nem renderizado, e a
importação múltipla continua atômica, com detecção de conflitos e credenciais cifradas.

## Editar, credenciais e compatibilidade

- Servidores criados por perfil guardam o identificador opcional `profile` na configuração
  canônica; ele nunca é enviado ao servidor remoto ou ao processo filho.
- A edição de um servidor de perfil reabre o formulário guiado (por exemplo, trocar a
  chave do SmarterASP.NET ou banco/endereço/porta/usuário/senha do DBHub sem editar JSON ou
  variáveis de ambiente). Se o perfil ficou incompatível com a configuração técnica, o
  formulário manual é usado como fallback sem descartar dados.
- Configurações anteriores sem `profile` continuam plenamente utilizáveis e não são
  convertidas automaticamente; ativação, `disabledTools`, credenciais criptografadas e
  cabeçalhos/ambiente adicionais são preservados.
- O gerenciador de credenciais lista também campos explicitamente marcados como
  confidenciais (`env.NAME`/`headers.NAME` persistidos em `secretFields`), sempre exibindo
  “Credencial configurada” em vez do valor.
- Em credenciais Bearer conhecidas (SmarterASP.NET, HTTP Bearer ou um
  `Authorization: Bearer` existente), a substituição aceita apenas o token/chave ou o valor
  com prefixo `Bearer` repetido e persiste exatamente um prefixo `Bearer`; valores vazios ou
  apenas com o nome do esquema são rejeitados antes da gravação. Basic e cabeçalhos
  personalizados permanecem valores completos e literais.
- A edição guiada do DBHub é não destrutiva: comando, argumentos (inclusive adicionais e sua
  ordem), diretório de trabalho, variáveis extras (mesmo iniciadas por `DB_` que não sejam
  gerenciadas pelo perfil), ativação, ferramentas desabilitadas e envelopes não alterados
  permanecem iguais; apenas os campos gerenciados pelo perfil são substituídos ao alternar
  explicitamente entre DSN e campos individuais.
- O perfil HTTP com chave de API registra o cabeçalho gerenciado em `apiKeyHeader`; trocar o
  cabeçalho remove o anterior, atualiza `secretFields` e preserva os demais cabeçalhos. Em
  configurações legadas ambíguas (vários cabeçalhos confidenciais sem metadados) ou perfis
  incompatíveis, o formulário manual é aberto com aviso, sem perder dados.

## Adicionar novos perfis durante o desenvolvimento

Os perfis vivem em `src/common/mcp-config-profiles.ts` como registros declarativos
tipados (`id`, nomes internacionais, descrição, documentação, campos com rótulo, dica,
tipo, obrigatoriedade, valor padrão, validação e confidencialidade) e funções puras de
transformação (`build`/`parse`/`onFieldChange`). O formulário guiado é genérico e
reutilizável; incluir um perfil não exige alterar o motor MCP, o CRUD ou duplicar
componentes. Toda validação, criptografia, resolução de credenciais e gravação continua
centralizada em `mcp-config-authority`/`mcp-secret-field`. Não crie marketplace, catálogo
remoto, plugins ou linguagem de templates.

## Limitações atuais

- OAuth não está implementado nesta versão.
- A criptografia cobre valores de `env` e `headers` classificados ou explicitamente
  marcados; credenciais colocadas em argumentos de comando ou na URL do transporte não
  possuem armazenamento seguro compatível e a TUI apenas informa essa limitação, sem movê-las
  silenciosamente.
- O teste de conexão verifica o transporte MCP e a descoberta de ferramentas; ele não testa
  a funcionalidade do serviço externo (por exemplo, acesso real ao banco de dados) e não
  executa ferramentas que possam modificar serviços externos.
- Um servidor desconhecido continua configurável manualmente, mas nomes de variáveis e
  cabeçalhos devem seguir a documentação do próprio servidor.

## Campos do servidor

| Campo           | Transporte   | Obrigatório                    | Descrição                                                                                                                                                                                                                                                                    |
| --------------- | ------------ | ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `type`          | ambos        | sim (inferido em stdio legado) | `stdio` ou `http`                                                                                                                                                                                                                                                            |
| `command`       | apenas stdio | sim                            | Executável a iniciar (`node`, `python`, `dotnet`, `npx`, caminho absoluto ou `.cmd` no Windows). Caminhos relativos com separador são resolvidos em relação ao `cwd` efetivo; comandos simples continuam sendo buscados no `PATH`. Para `npx`, `-y` é adicionado se ausente. |
| `args`          | apenas stdio | não                            | Argumentos do comando                                                                                                                                                                                                                                                        |
| `env`           | apenas stdio | não                            | Variáveis de ambiente entregues ao processo; credenciais configuradas são repassadas                                                                                                                                                                                         |
| `cwd`           | apenas stdio | não                            | Diretório de trabalho; absoluto ou relativo à raiz do projeto. O padrão é a raiz do projeto.                                                                                                                                                                                 |
| `url`           | apenas http  | sim                            | Endpoint HTTP(S) exato (Streamable HTTP)                                                                                                                                                                                                                                     |
| `headers`       | apenas http  | não                            | Cabeçalhos HTTP enviados em todas as requisições                                                                                                                                                                                                                             |
| `disabled`      | ambos        | não                            | `true` desativa o servidor sem apagar a entrada, cancelando operações pendentes e encerrando processos                                                                                                                                                                       |
| `disabledTools` | ambos        | não                            | Nomes de ferramentas ocultadas do assistente; alterações atualizam o catálogo sem reiniciar o servidor nem exigir nova confiança                                                                                                                                             |
| `profile`       | ambos        | não                            | Identificador opcional do perfil guiado usado na edição; metadado local, nunca enviado ao servidor remoto ou processo filho                                                                                                                                                      |
| `secretFields`  | ambos        | não                            | Identificadores explícitos de campos confidenciais personalizados (`env.NOME` ou `headers.NOME`); validados e usados pela classificação/criptografia                                                                                                                                  |

Campos do outro transporte são rejeitados (por exemplo, `url` em `stdio` ou
`cwd` em `http`). Nomes de servidor `__proto__`, `constructor` e `prototype`
são rejeitados.

### Exemplos por stack

```json
{
  "servers": {
    "node": { "type": "stdio", "command": "node", "args": ["servers/mcp.mjs"] },
    "python": { "type": "stdio", "command": "python", "args": ["-m", "my_mcp_server"] },
    "dotnet": { "type": "stdio", "command": "dotnet", "args": ["run", "--project", "McpServer"] }
  }
}
```

No Windows, comandos `.cmd` são iniciados diretamente com os argumentos
corretamente escapados, sem shell intermediário para executáveis comuns.

## Transportes e versões de protocolo

O cliente usa o SDK oficial TypeScript `@modelcontextprotocol/client` v2 por
trás de um adaptador interno. Transportes suportados:

- **STDIO** (`command`, `args`, `env`, `cwd`) para servidores locais.
- **Streamable HTTP** (`url`, `headers`) para servidores locais ou remotos. O
  endpoint configurado é usado exatamente como escrito; nenhum caminho é
  acrescentado e não há fallback automático para outros transportes.

A negociação cobre as gerações 2025 (`2025-11-25`, `2025-06-18`, `2025-03-26`,
`2024-11-05`, `2024-10-07`) e a geração 2026 (`2026-07-28`), decidida pelo
cliente em tempo de conexão. Não há OAuth nem transporte HTTP+SSE legado
implementado por este produto.

## Segredos e confiança

Mantenha segredos fora do texto simples. O fluxo normal é a central `/mcp`:
cadastre o servidor com o cabeçalho/variável sensível no próprio formulário (ou
em **Gerenciar credenciais**) e o valor é cifrado antes de ser gravado. Para
compatibilidade, o mesmo segredo pode ser gravado por:

```text
/mcp-set-secret <serverId> env.GITHUB_PERSONAL_ACCESS_TOKEN
/mcp-set-secret <serverId> headers.Authorization
```

O comando pergunta o valor e o armazena cifrado em `.dscode/mcp.json`. A classificação preserva as regras legadas (`_TOKEN`, `_API_KEY`, `_SECRET`, `_PASSWORD` e os cabeçalhos `Authorization`, `Proxy-Authorization`, `X-API-Key`) e reconhece também nomes conhecidos/strings de conexão potencialmente confidenciais (`DSN`, `DATABASE_URL`, `CONNECTION_STRING`, `PASSWORD`, `TOKEN`, `API_KEY`, `SECRET`, entre outros), campos explicitamente confidenciais declarados pelo perfil e campos personalizados persistidos em `secretFields` (`env.NOME`/`headers.NOME`). Esses identificadores são validados e restritos aos containers `env`/`headers`. A descriptografia ocorre apenas em memória; uma falha de descriptografia bloqueia somente o servidor afetado.

Servidores de projeto, de especificação e de skills locais exigem confiança
antes de iniciar; apenas skills embutidas controladas pelo produto dispensam a
decisão. A aprovação é vinculada à identidade efetiva da configuração aprovada
(projeto, origem, transporte, comando, argumentos, diretório de trabalho,
endpoint e configuração relevante, incluindo `env`/`headers`). Alterações
materiais invalidam a aprovação anterior e exigem nova decisão.

As decisões permanentes ficam em `~/.dscode/mcp-trust.json` (fora do projeto),
contendo apenas o resumo criptográfico da configuração e a data — nunca valores
de credenciais. Arquivos do projeto, incluindo o antigo
`trust.mcpServers` em `.dscode/settings.json`, não fabricam aprovação.
**Permitir uma vez** vale apenas para uma conexão; **Negar** impede a conexão e
uma negação explícita vigente prevalece sobre uma aprovação permanente anterior
para a mesma configuração. Aprovar um servidor não reinicia servidores saudáveis
independentes. Confiar em um servidor não autoriza irrestritamente suas
ferramentas.

## Políticas, permissões e uso

Regras de steering em `AGENTS.md` seguem o formato:

```text
- MCP: allow mcp__github__*
- MCP: ask mcp__postgres__query
- MCP: deny mcp__shell__exec
```

Regras de skill valem apenas para os servidores efetivamente pertencentes
àquela skill (vinculadas ao proprietário e ao nome do servidor): uma skill não
autoriza um servidor de projeto ou de outra skill que apenas compartilhe o mesmo
nome textual, e regras legadas ambíguas não ampliam autorização quando não
correspondem ao nome exportado da identidade atual. A política MCP não substitui
a autoridade geral de permissões do DsCode: `deny` sempre bloqueia, `ask` depende
de autorização efetivamente concedida conforme a política geral e `allow` não
contorna restrições superiores. Em sessões autônomas do SDD, um `ask` impossível
de responder é negado (fail closed). O escopo, a conexão, o estado de
desativação e `disabledTools` são validados de novo no momento da execução, e o
`AbortSignal` do executor chega ao transporte. A tela de políticas do `/mcp`
usa a mesma política efetiva aplicada no dispatch.

Digite `/mcp` para abrir a **central de gerenciamento** de servidores MCP. Ela é
o caminho principal para cadastrar, importar, editar, testar, desativar e
excluir servidores, sem editar JSON manualmente. A mesma central é aberta pelo
menu de comandos e pela área MCP de `/settings` (**Gerenciar servidores MCP**);
Esc retorna à origem da navegação. Para invocar uma ferramenta, descreva a
tarefa na conversa.

Na tela principal:

- **+ Novo servidor** abre o formulário de cadastro. Escolha o tipo de conexão
  (**Processo local — STDIO** ou **Endpoint HTTP**) e preencha apenas os campos
  daquele transporte. Argumentos são uma lista ordenada de strings (preserva
  espaços, aspas e caminhos). **Configurações avançadas** revela diretório de
  trabalho e variáveis de ambiente (o padrão do diretório é a raiz do projeto).
  **Estado inicial** permite cadastrar já desativado.
- **+ Importar configuração JSON** aceita `{ "servers": { ... } }`,
  `{ "mcpServers": { ... } }` (formato apenas de importação) ou a configuração de
  um único servidor. A análise é local e determinística: nada é executado,
  instalado ou conectado. O JSON colado não é reproduzido no terminal (pode
  conter credenciais): a tela mostra apenas o tamanho recebido e a revisão ocorre
  no formulário, com os campos sensíveis protegidos. Entradas inválidas e
  conflitos de nome são exibidos; com vários servidores, você escolhe quais
  importar; um conflito oferece cancelar a entrada, escolher outro nome ou editar
  o servidor existente. Um conflito nunca sobrescreve o servidor existente, e o
  conjunto confirmado é gravado uma única vez: se qualquer entrada escolhida
  falhar antes da gravação, nada é gravado e a central indica qual entrada
  revisar.
- **Enter** em um servidor abre o menu de ações: **Editar configuração**,
  **Testar conexão**, **Ferramentas e permissões**, **Gerenciar credenciais**,
  **Histórico e diagnóstico**, **Desativar/Ativar servidor** e **Excluir
  servidor**. Servidores de skill, spec ou sessão aparecem com sua origem e não
  podem ser editados nem excluídos pela central (somente leitura). Servidores
  aguardando autorização também abrem o menu, com **Revisar autorização** como
  ação prioritária, sem impedir editar, gerenciar credenciais, desativar,
  diagnosticar ou excluir.
- **Editar** reutiliza o mesmo formulário com os valores atuais; o identificador
  do servidor não muda depois do cadastro (preserva confiança, permissões,
  identidade das ferramentas e o AAD das credenciais). Os campos de texto usam o
  editor canônico (setas, Home/End, Delete, colagem e Ctrl+U para limpar) e
  credenciais permanecem mascaradas. Trocar o transporte pede confirmação quando
  descarta campos do transporte anterior. Cancelar com alterações não salvas pede
  confirmação de descarte.
- **Testar conexão** faz uma verificação real: reutiliza a conexão ativa para
  uma chamada de protocolo (`tools/list`, sem executar ferramentas de negócio)
  ou usa o fluxo canônico de reconexão quando necessário, informando o resultado
  e o motivo. Servidor desativado pede ativação antes.
- **Ferramentas e permissões** lista as ferramentas descobertas com
  disponibilidade e permissão efetiva (**Permitir/Perguntar/Negar**) e mostra o
  resultado efetivo da decisão. A escolha grava uma regra individual da
  ferramenta exata, com precedência sobre padrões abrangentes; **Perguntar** grava
  uma regra `ask` explícita e **Restaurar política padrão** remove apenas a regra
  individual daquela ferramenta. Também permite desabilitar/reabilitar
  ferramentas (`disabledTools`, apenas em servidores do projeto) e consultar
  descrição e histórico de execução. Desabilitar uma ferramenta não reinicia a
  conexão.
- **Gerenciar credenciais** mostra apenas "Credencial configurada" para
  credenciais persistidas, com ações de substituir (entrada mascarada) e remover.
  Cabeçalhos sensíveis são reconhecidos sem distinção de maiúsculas; o valor novo
  é cifrado pela autoridade única com o AAD `mcp:<serverId>:<fieldPath>`.
- **Histórico e diagnóstico** reúne execuções, erros e ações de recuperação
  (editar configuração, gerenciar credenciais, tentar novamente, revisar
  autorização).
- **Desativar** grava `disabled: true` em `.dscode/mcp.json`, cancela operações
  pendentes e mantém o servidor visível; **Ativar** remove a desativação e
  sincroniza a configuração preservada. **Excluir** pede confirmação com a opção
  não destrutiva selecionada por padrão e avisa quando um servidor de menor
  precedência com o mesmo nome passará a valer.
- **Reconectar** relê `.dscode/mcp.json` pela autoridade de configuração, encerra
  a conexão anterior e pede nova autorização quando a configuração executável
  mudou; reconexões concorrentes resultam em uma única conexão ativa.
- Erros de comando inexistente, processo encerrado, timeout, versão incompatível,
  endpoint inválido, confiança pendente e falha de autenticação aparecem com
  diagnósticos distinguíveis.

Toda escrita passa pela mesma autoridade de configuração
(`src/common/mcp-config-authority.ts`): o documento vigente é relido, apenas a
entrada afetada muda, as demais são preservadas e o arquivo é gravado
atomicamente. Um `.dscode/mcp.json` inválido é informado e nunca sobrescrito.
Entradas persistidas rejeitadas pelo schema continuam visíveis na central como
**Configuração inválida**, com diagnóstico, edição dos campos recuperáveis e
exclusão; elas não são conectadas nem publicam ferramentas. Se a entrada editada
mudou depois que o formulário foi aberto, a central avisa em vez de sobrescrever.
`/mcp-set-secret` continua disponível por compatibilidade, mas o fluxo normal é
a própria central.

Resultados de ferramentas preservam texto e `structuredContent`; `isError` é
interpretado e nunca é registrado como sucesso. Conteúdo binário (imagem, áudio,
blob) não é enviado em base64 ao modelo: é indicado como modalidade não
renderizada em texto. Credenciais conhecidas configuradas para o servidor
(`env`/`headers` classificados como segredo) são redigidas antes da publicação
em resultado textual, `structuredContent`, histórico de execução, logs e
diagnósticos, preservando o conteúdo legítimo.

O encerramento de um servidor local (desconexão, desativação, remoção,
encerramento do manager ou falha) termina o processo e seus descendentes
controlados: no Windows via árvore de processos, em POSIX pela captura da árvore
com identidade de início antes dos sinais, sem atingir processos não
relacionados nem PIDs reutilizados.

## Solução de problemas

- **Servidor não inicia:** confira se o comando existe, o `cwd` é válido, as
  variáveis configuradas estão corretas e se a confiança foi concedida.
- **Servidor não aparece:** valide a sintaxe de `.dscode/mcp.json` e veja o
  diagnóstico exibido pelo `/mcp`.
- **Ferramentas não aparecem:** verifique `disabledTools`, o estado do servidor
  e as capacidades anunciadas pelo servidor.
- **Windows:** comandos `.cmd` são suportados; caminhos com espaços devem estar
  entre aspas no próprio `.cmd`.

## Limitações atuais

- Prompts e resources são descobertos quando o servidor os anuncia, mas não têm
  superfície própria na TUI nesta versão.
- Conteúdo binário retornado por ferramentas não é renderizado multimodalmente.
- Em POSIX a enumeração de descendentes depende do utilitário `ps`; onde ele não
  estiver disponível apenas o processo raiz é sinalizado.

## Escrever seu próprio servidor MCP

Servidores MCP seguem a [especificação Model Context Protocol](https://modelcontextprotocol.io/)
e falam JSON-RPC 2.0. O SDK oficial TypeScript pode ser usado para implementar
servidores STDIO e Streamable HTTP compatíveis.
