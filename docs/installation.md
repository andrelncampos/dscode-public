# Instalação, diagnóstico e recuperação

Este documento cobre os canais de instalação do DsCode e o fluxo canônico para
usar um build local como comando global **independente do checkout de
desenvolvimento**.

> **Veja também:** [Manual do usuário](manual/README.md) · [Guia de uso](manual/guia.md) · [Configuração](configuration.md)

## 1. Instalação operacional (canal público)

Rode um destes comandos, no PowerShell (Windows) ou no terminal (Linux). Não é
preciso ser administrador nem ter o Node.js: o binário é autocontido.

```powershell
irm https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.ps1 | iex
```

```bash
curl -fsSL https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.sh | sh
```

O script baixa a versão mais recente, confere o SHA-256 com o `checksums.txt`,
extrai em `%LOCALAPPDATA%\Programs\dscode` (Windows) ou `~/.local/share/dscode`
(Linux) e roda `dscode --install`.

**À mão:** baixe o pacote na [página de releases](https://github.com/andrelncampos/dscode-public/releases)
(`dscode-vX.Y.Z-windows-x64.zip` ou `dscode-vX.Y.Z-linux-x64.tar.gz`), extraia em
uma pasta definitiva, abra um terminal nela e rode `.\dscode --install` (Windows)
ou `./dscode --install` (Linux).

**O que o `--install` altera:** no Windows, acrescenta a pasta do programa ao
`PATH` do seu usuário e preserva as outras entradas. No Linux, cria
`~/.local/bin/dscode` e, se essa pasta não estiver no `PATH`, acrescenta uma linha
identificada em `~/.profile`, `~/.bashrc` e `~/.zshrc`, quando existirem. Pode ser
repetido. `dscode --uninstall` desfaz só isso; os arquivos ficam na pasta.

Terminais e o Claude Code que já estavam abertos precisam ser reabertos.

Para confirmar a instalação:

```bash
dscode --version
dscode --self-check
```

A distribuição binária **não** depende de `package.json`, `dist/` nem do canal
npm: o runtime é o bundle portátil (`dscode.mjs` + `dscode-runtime.mjs`) ou o
executável SEA. O `--self-check` reconhece esse formato e não exige artefatos
exclusivos do layout npm.

## 2. Instalação global de um build local (`npm run install:local`)

Requisitos: Node.js 24+ e as dependências de desenvolvimento instaladas
(`npm install`).

```bash
npm run install:local
```

O comando é o fluxo oficial para transformar o checkout atual em comando global
operacional. Ele executa, em ordem, e interrompe no primeiro erro:

1. resolve a raiz do próprio repositório (independente do diretório de execução);
2. confere a versão de Node suportada e as dependências de build;
3. executa `npm run bundle`;
4. verifica `bin/dscode.mjs`, `dist/cli.js`, `dist/cli-runtime.js` e o sidecar
   `dist/cli-runtime.js.recognizer.json` (arquivos regulares, não vazios,
   `bundleHash` coerente com o runtime, `packageVersion` igual ao manifesto,
   identidade do reconhecedor igual à fonte e `--version` igual à versão);
5. gera o tarball local em um diretório de staging controlado;
6. inspeciona o conteúdo real do tarball antes de instalar e rejeita pacotes
   incompletos (bootstrap, runtime, sidecar, assets, documentos ou manifesto
   divergente);
7. valida o candidato em um prefixo de staging isolado (`--version`, `--help`,
   `-v`, `-h`, `--self-check`, precedência, `NODE_ENV` e caminho leve sem runtime);
8. só então instala o tarball globalmente (`npm install -g <tarball>`, sem
   registry e sem `npm link`) e confirma que a instalação é um diretório real,
   fora do checkout;
9. confirma o shim do comando global, ausência de shims obsoletos/concorrentes
   no PATH e executa `--version`, `--help` e `--self-check` a partir de um
   diretório temporário vazio.

Opções:

```bash
npm run install:local -- --prefix <dir>   # instala em um prefixo isolado
npm run install:local -- --diagnose       # diagnóstico somente leitura
```

O fluxo não executa a suíte de testes do DsCode, não publica no registry npm,
não altera `private: true` e não modifica políticas do sistema operacional.

## 3. Desenvolvimento (`npm link`)

`npm link` continua disponível apenas como mecanismo de desenvolvimento. Ele
cria um link simbólico do pacote global para o checkout, e o comando aponta para
`dist/cli.js` — um artefato gerado e ignorado pelo Git. Se `dist/cli.js` não
existir (checkout limpo, rebuild, troca de branch ou remoção do artefato), o
comando global quebra. Para uso operacional, prefira o binário oficial ou
`npm run install:local`.

## 4. Ponto de entrada estável

O campo `bin` do pacote aponta para `bin/dscode.mjs`, um launcher versionado e
não gerado pelo build:

```text
shim do npm → bin/dscode.mjs → dist/cli.js → dist/cli-runtime.js
```

- `bin/dscode.mjs` resolve o próprio diretório, localiza `dist/cli.js` e o
  importa no mesmo processo (preservando argumentos e diretório de trabalho).
- Se `dist/cli.js` estiver ausente, o launcher informa que a instalação está
  incompleta, mostra o caminho esperado e sai com código diferente de zero.
- `dist/cli.js` continua sendo o dono dos comandos leves (`--version`, `-v`,
  `--help`, `-h`), da atribuição de `NODE_ENV=production` e da configuração TLS.
- Se o runtime (`dist/cli-runtime.js`) estiver ausente, qualquer comando que
  precise dele (`--self-check`, inicialização interativa) recebe o mesmo tipo de
  diagnóstico acionável, sem stack trace de resolução de módulo.

## 5. Diagnóstico

```bash
npm run install:local -- --diagnose
dscode --self-check
```

O diagnóstico de instalação reporta o prefixo global, o estado do pacote
(`intact`, `missing`, `linked`, `incomplete`, `broken`), o alvo de links, todos
os shims do DsCode encontrados no PATH com seu estado e eventuais conflitos
entre instalações concorrentes, incluindo os caminhos envolvidos.

O `--self-check` distingue, entre outros:

- caminho de entrada ausente (`missing entry`);
- bootstrap ausente (`missing bootstrap artifact`);
- runtime ausente (`missing runtime artifact`);
- manifesto ou sidecar ausente/inválido;
- artefato vazio ou incoerente;
- assets ausentes ou vazios;
- dependências de runtime ausentes;
- instalação incompatível (layout não reconhecido);
- versão divergente entre manifesto e artefato construído.

## 6. Recuperação

Antes de alterar a instalação global, `install:local` verifica a instalação
anterior. Se ela for um diretório real, íntegro e independente do checkout, o
pacote e os shims anteriores são preservados no staging (com a cópia verificada);
se a instalação ou a verificação pós-instalação do candidato falhar, o fluxo
restaura o pacote e os shims preservados e verifica o comando restaurado antes de
encerrar com erro. Se a preservação falhar, a atualização é abortada antes de
modificar a instalação global.

Se a instalação anterior for um link para o checkout, estiver incompleta ou não
existir, nada é copiado e o fluxo informa que não há instalação anterior
recuperável. O fluxo não executa reinstalação automática em segundo plano, não
entra em loop e não eleva privilégios.

Recuperação manual: reinstale o binário oficial da release ou execute
`npm run install:local` a partir de um checkout íntegro.

## 7. Preservação de dados do usuário

A instalação global substitui apenas o pacote instalado e os shims do comando.
Configurações do projeto (`.dscode/settings.json`), credenciais, sessões,
históricos, projetos e artefatos SDD não são tocados.

## 8. Limitação conhecida

Se um produto de segurança remover o próprio launcher estável (`bin/dscode.mjs`),
não há como o DsCode emitir diagnóstico a partir do comando instalado. A solução
não contorna controles de segurança; nesse caso, documente a detecção e consulte
o fornecedor do produto ou o administrador responsável.
